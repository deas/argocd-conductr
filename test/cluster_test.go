package test

import (
	"context"

	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	"k8s.io/apimachinery/pkg/apis/meta/v1/unstructured"
	"k8s.io/apimachinery/pkg/runtime/schema"
	"k8s.io/client-go/dynamic"
	"k8s.io/client-go/kubernetes"
	"k8s.io/client-go/rest"
	"k8s.io/client-go/tools/clientcmd"
)

var applicationsResource = schema.GroupVersionResource{
	Group: "argoproj.io", Version: "v1alpha1", Resource: "applications",
}

// restConfig loads the current kubeconfig context, like kubectl does.
func restConfig() (*rest.Config, error) {
	return clientcmd.NewNonInteractiveDeferredLoadingClientConfig(
		clientcmd.NewDefaultClientConfigLoadingRules(),
		&clientcmd.ConfigOverrides{},
	).ClientConfig()
}

func newClientset() (*kubernetes.Clientset, error) {
	config, err := restConfig()
	if err != nil {
		return nil, err
	}
	return kubernetes.NewForConfig(config)
}

func newDynamicClient() (*dynamic.DynamicClient, error) {
	config, err := restConfig()
	if err != nil {
		return nil, err
	}
	return dynamic.NewForConfig(config)
}

// readHubState lists what the Baseline is evaluated from; it only reads.
func readHubState(ctx context.Context, client dynamic.Interface) (HubState, error) {
	apps, err := readApps(ctx, client)
	return HubState{Apps: apps}, err
}

func readApps(ctx context.Context, client dynamic.Interface) ([]AppState, error) {
	list, err := client.Resource(applicationsResource).Namespace(metav1.NamespaceAll).
		List(ctx, metav1.ListOptions{})
	if err != nil {
		return nil, err
	}
	apps := make([]AppState, 0, len(list.Items))
	for _, item := range list.Items {
		apps = append(apps, appState(item))
	}
	return apps, nil
}

func appState(app unstructured.Unstructured) AppState {
	return AppState{
		Namespace: app.GetNamespace(),
		Name:      app.GetName(),
		Sync:      statusField(app, "sync", "status"),
		Health:    statusField(app, "health", "status"),
		Message:   optionalStatusField(app, "health", "message"),
	}
}

func statusField(app unstructured.Unstructured, fields ...string) string {
	if value := optionalStatusField(app, fields...); value != "" {
		return value
	}
	return "Unknown"
}

func optionalStatusField(app unstructured.Unstructured, fields ...string) string {
	value, _, _ := unstructured.NestedString(app.Object, append([]string{"status"}, fields...)...)
	return value
}
