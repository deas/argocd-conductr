package test

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"slices"
	"strings"
	"time"

	corev1 "k8s.io/api/core/v1"
	apiextensionsv1 "k8s.io/apiextensions-apiserver/pkg/apis/apiextensions/v1"
	apierrors "k8s.io/apimachinery/pkg/api/errors"
	"k8s.io/apimachinery/pkg/api/meta"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	"k8s.io/apimachinery/pkg/apis/meta/v1/unstructured"
	"k8s.io/apimachinery/pkg/types"
	"k8s.io/apimachinery/pkg/util/wait"
	utilyaml "k8s.io/apimachinery/pkg/util/yaml"
	"k8s.io/client-go/discovery"
	"k8s.io/client-go/discovery/cached/memory"
	"k8s.io/client-go/dynamic"
	"k8s.io/client-go/rest"
	"k8s.io/client-go/restmapper"
	"sigs.k8s.io/controller-runtime/pkg/envtest"
	"sigs.k8s.io/yaml"
)

var crdResource = apiextensionsv1.SchemeGroupVersion.WithResource("customresourcedefinitions")

const (
	repoRoot     = ".."
	fieldManager = "argocd-controller"
	// Argo CD retries a failed sync; one more pass models that for objects
	// that only needed something applied after them.
	applyPasses = 2
)

// renderedApp is one Argo CD app as tools/validate.sh leaves it.
type renderedApp struct {
	Name        string   `json:"name"`
	Namespace   string   `json:"namespace"`
	SyncOptions []string `json:"syncOptions"`
	Objects     []*unstructured.Unstructured
}

type appObject struct {
	App    renderedApp
	Object *unstructured.Unstructured
}

// rehearse renders env, applies it to a throwaway API server the way Argo CD
// would sync it from scratch, and stops the server again.
func rehearse(ctx context.Context, env, renderDir string, log io.Writer) (RehearsalResult, error) {
	if err := renderEnv(env, renderDir, log); err != nil {
		return RehearsalResult{}, err
	}
	apps, err := readRender(renderDir)
	if err != nil {
		return RehearsalResult{}, err
	}
	return withAPIServer(func(cfg *rest.Config) (RehearsalResult, error) {
		return applyApps(ctx, cfg, apps)
	})
}

func renderEnv(env, renderDir string, log io.Writer) error {
	cmd := exec.Command("tools/validate.sh", env, renderDir)
	cmd.Dir = repoRoot
	cmd.Env = append(os.Environ(), "KUBECONFORM=skip")
	cmd.Stdout, cmd.Stderr = log, log
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("tools/validate.sh %s: %w", env, err)
	}
	return nil
}

func readRender(renderDir string) ([]renderedApp, error) {
	entries, err := os.ReadDir(renderDir)
	if err != nil {
		return nil, err
	}
	var apps []renderedApp
	for _, entry := range entries {
		app, err := readApp(filepath.Join(renderDir, entry.Name()))
		if err != nil {
			return nil, fmt.Errorf("render of app %s: %w", entry.Name(), err)
		}
		apps = append(apps, app)
	}
	return apps, nil
}

func readApp(dir string) (renderedApp, error) {
	var app renderedApp
	description, err := os.ReadFile(filepath.Join(dir, "app.json"))
	if err != nil {
		return app, err
	}
	if err := json.Unmarshal(description, &app); err != nil {
		return app, err
	}
	app.Objects, err = readObjects(filepath.Join(dir, "manifests.yaml"))
	return app, err
}

func readObjects(path string) ([]*unstructured.Unstructured, error) {
	file, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	defer file.Close()
	decoder := utilyaml.NewYAMLOrJSONDecoder(file, 4096)
	var objects []*unstructured.Unstructured
	for {
		var content map[string]any
		err := decoder.Decode(&content)
		if errors.Is(err, io.EOF) {
			return objects, nil
		}
		if err != nil {
			return nil, err
		}
		if len(content) > 0 {
			objects = append(objects, &unstructured.Unstructured{Object: content})
		}
	}
}

// withAPIServer runs use against a fresh envtest kube-apiserver and etcd, on
// ports and in a temp directory envtest picks, and always stops them.
func withAPIServer(use func(*rest.Config) (RehearsalResult, error)) (result RehearsalResult, err error) {
	assets, err := envtestAssets()
	if err != nil {
		return result, err
	}
	server := &envtest.Environment{BinaryAssetsDirectory: assets}
	cfg, err := server.Start()
	if err != nil {
		return result, fmt.Errorf("starting the throwaway API server: %w", err)
	}
	defer func() { err = errors.Join(err, server.Stop()) }()
	return use(cfg)
}

// envtestAssets is KUBEBUILDER_ASSETS when set, else the envtest binaries
// mise pins in .tool-versions.
func envtestAssets() (string, error) {
	if assets := os.Getenv("KUBEBUILDER_ASSETS"); assets != "" {
		return assets, nil
	}
	cmd := exec.Command("mise", "where", "github:kubernetes-sigs/controller-tools")
	cmd.Dir = repoRoot
	out, err := cmd.Output()
	if err != nil {
		return "", fmt.Errorf("finding the envtest binaries (mise install): %w", err)
	}
	return filepath.Join(strings.TrimSpace(string(out)), "envtest"), nil
}

type cluster struct {
	client dynamic.Interface
	mapper *restmapper.DeferredDiscoveryRESTMapper
}

func applyApps(ctx context.Context, cfg *rest.Config, apps []renderedApp) (RehearsalResult, error) {
	c, err := connect(cfg)
	if err != nil {
		return RehearsalResult{}, err
	}
	crds, namespaces, rest := phases(objectsOf(apps))
	refusals := c.applyAll(ctx, crds)
	refusals = append(refusals, c.awaitEstablished(ctx, crds)...)
	c.mapper.Reset()
	refusals = append(refusals, c.createNamespaces(ctx, apps)...)
	refusals = append(refusals, c.applyAll(ctx, namespaces)...)
	uncovered, mapped := c.splitUncovered(rest)
	refusals = append(refusals, c.applyWithRetry(ctx, mapped)...)
	return RehearsalResult{Refusals: refusals, Uncovered: uncovered}, nil
}

func connect(cfg *rest.Config) (cluster, error) {
	client, err := dynamic.NewForConfig(cfg)
	if err != nil {
		return cluster{}, err
	}
	discover, err := discovery.NewDiscoveryClientForConfig(cfg)
	if err != nil {
		return cluster{}, err
	}
	return cluster{client: client, mapper: restmapper.NewDeferredDiscoveryRESTMapper(memory.NewMemCacheClient(discover))}, nil
}

func objectsOf(apps []renderedApp) []appObject {
	var objects []appObject
	for _, app := range apps {
		for _, object := range app.Objects {
			objects = append(objects, appObject{App: app, Object: object})
		}
	}
	return objects
}

// phases splits objects the way a sync from scratch needs them: CRDs, then
// Namespaces, then the rest with webhooks and APIServices last, since with
// no controllers running they would refuse or hide everything after them.
func phases(objects []appObject) (crds, namespaces, rest []appObject) {
	var last []appObject
	for _, object := range objects {
		switch object.Object.GroupVersionKind().GroupKind().String() {
		case "CustomResourceDefinition.apiextensions.k8s.io":
			crds = append(crds, object)
		case "Namespace":
			namespaces = append(namespaces, object)
		case "ValidatingWebhookConfiguration.admissionregistration.k8s.io",
			"MutatingWebhookConfiguration.admissionregistration.k8s.io",
			"APIService.apiregistration.k8s.io":
			last = append(last, object)
		default:
			rest = append(rest, object)
		}
	}
	return crds, namespaces, append(rest, last...)
}

func (c cluster) splitUncovered(objects []appObject) (uncovered []ObjectRef, mapped []appObject) {
	for _, object := range objects {
		if _, err := c.mapping(object.Object); meta.IsNoMatchError(err) {
			uncovered = append(uncovered, refOf(object))
		} else {
			mapped = append(mapped, object)
		}
	}
	return uncovered, mapped
}

func (c cluster) applyWithRetry(ctx context.Context, objects []appObject) []Refusal {
	pending := objects
	var refusals []Refusal
	for range applyPasses {
		refusals = c.applyAll(ctx, pending)
		pending = refusedObjects(objects, refusals)
	}
	return refusals
}

func refusedObjects(objects []appObject, refusals []Refusal) []appObject {
	var refused []appObject
	for _, object := range objects {
		if slices.ContainsFunc(refusals, func(r Refusal) bool { return r.Object == refOf(object) }) {
			refused = append(refused, object)
		}
	}
	return refused
}

func (c cluster) applyAll(ctx context.Context, objects []appObject) []Refusal {
	var refusals []Refusal
	for _, object := range objects {
		if err := c.apply(ctx, object); err != nil {
			refusals = append(refusals, Refusal{Object: refOf(object), Message: err.Error()})
		}
	}
	return refusals
}

// apply sends one object the way Argo CD's server-side apply does, with
// unknown and duplicate fields refused.
func (c cluster) apply(ctx context.Context, object appObject) error {
	mapping, err := c.mapping(object.Object)
	if err != nil {
		return err
	}
	resource := c.resourceFor(mapping, object)
	if object.Object.GetName() == "" && object.Object.GetGenerateName() != "" {
		_, err = resource.Create(ctx, object.Object, metav1.CreateOptions{FieldManager: fieldManager, FieldValidation: "Strict"})
		return err
	}
	body, err := json.Marshal(object.Object)
	if err != nil {
		return err
	}
	force := true
	_, err = resource.Patch(ctx, object.Object.GetName(), types.ApplyPatchType, body,
		metav1.PatchOptions{FieldManager: fieldManager, Force: &force, FieldValidation: "Strict"})
	return err
}

func (c cluster) mapping(object *unstructured.Unstructured) (*meta.RESTMapping, error) {
	gvk := object.GroupVersionKind()
	return c.mapper.RESTMapping(gvk.GroupKind(), gvk.Version)
}

// resourceFor places a namespaced object without a namespace in its app's
// destination namespace, as Argo CD does, and strips one from a
// cluster-scoped object.
func (c cluster) resourceFor(mapping *meta.RESTMapping, object appObject) dynamic.ResourceInterface {
	if mapping.Scope.Name() != meta.RESTScopeNameNamespace {
		object.Object.SetNamespace("")
		return c.client.Resource(mapping.Resource)
	}
	if object.Object.GetNamespace() == "" {
		object.Object.SetNamespace(orDefault(object.App.Namespace, "default"))
	}
	return c.client.Resource(mapping.Resource).Namespace(object.Object.GetNamespace())
}

func orDefault(value, fallback string) string {
	if value == "" {
		return fallback
	}
	return value
}

func (c cluster) awaitEstablished(ctx context.Context, crds []appObject) []Refusal {
	var refusals []Refusal
	for _, crd := range crds {
		if err := c.awaitCRD(ctx, crd.Object.GetName()); err != nil {
			refusals = append(refusals, Refusal{Object: refOf(crd), Message: "not established: " + err.Error()})
		}
	}
	return refusals
}

func (c cluster) awaitCRD(ctx context.Context, name string) error {
	crds := c.client.Resource(crdResource)
	return wait.PollUntilContextTimeout(ctx, 100*time.Millisecond, 30*time.Second, true,
		func(ctx context.Context) (bool, error) {
			crd, err := crds.Get(ctx, name, metav1.GetOptions{})
			if apierrors.IsNotFound(err) {
				return false, errors.New("never created")
			}
			return err == nil && established(crd), err
		})
}

func established(crd *unstructured.Unstructured) bool {
	conditions, _, _ := unstructured.NestedSlice(crd.Object, "status", "conditions")
	return slices.ContainsFunc(conditions, func(condition any) bool {
		fields, _ := condition.(map[string]any)
		return fields["type"] == "Established" && fields["status"] == "True"
	})
}

// createNamespaces does what CreateNamespace=true does: create the app's
// destination namespace before its objects.
func (c cluster) createNamespaces(ctx context.Context, apps []renderedApp) []Refusal {
	var refusals []Refusal
	for _, app := range apps {
		if !slices.Contains(app.SyncOptions, "CreateNamespace=true") || app.Namespace == "" {
			continue
		}
		if err := c.createNamespace(ctx, app.Namespace); err != nil {
			refusals = append(refusals, Refusal{Object: ObjectRef{App: app.Name, Kind: "Namespace", Name: app.Namespace}, Message: err.Error()})
		}
	}
	return refusals
}

func (c cluster) createNamespace(ctx context.Context, name string) error {
	namespace := &unstructured.Unstructured{Object: map[string]any{
		"apiVersion": "v1", "kind": "Namespace", "metadata": map[string]any{"name": name}}}
	_, err := c.client.Resource(corev1.SchemeGroupVersion.WithResource("namespaces")).
		Create(ctx, namespace, metav1.CreateOptions{FieldManager: fieldManager})
	if apierrors.IsAlreadyExists(err) {
		return nil
	}
	return err
}

func refOf(object appObject) ObjectRef {
	gvk := object.Object.GroupVersionKind()
	return ObjectRef{App: object.App.Name, Group: gvk.Group, Kind: gvk.Kind,
		Namespace: object.Object.GetNamespace(), Name: orDefault(object.Object.GetName(), object.Object.GetGenerateName())}
}

// readRuntimeCRDs reads the Env's checked-in runtime-CRD list; an Env
// without one has none.
func readRuntimeCRDs(env string) ([]RuntimeCRD, error) {
	content, err := os.ReadFile(runtimeCRDsPath(env))
	if errors.Is(err, os.ErrNotExist) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	var list []RuntimeCRD
	return list, yaml.UnmarshalStrict(content, &list)
}

func runtimeCRDsPath(env string) string {
	return filepath.Join("rehearsal", "runtime-crds", env+".yaml")
}
