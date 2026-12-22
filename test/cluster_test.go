package test

import (
	"context"
	"encoding/json"
	"fmt"
	"os"
	"time"

	corev1 "k8s.io/api/core/v1"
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

// hubContextEnv names the kubeconfig context of the Hub (the Makefile sets it
// from HUB_CLUSTER); unset, the current context is used, like kubectl does.
const hubContextEnv = "HUB_CONTEXT"

// reachTimeout bounds the one call that proves the cluster answers at all.
const reachTimeout = 10 * time.Second

func kubeconfig() clientcmd.ClientConfig {
	return clientcmd.NewNonInteractiveDeferredLoadingClientConfig(
		clientcmd.NewDefaultClientConfigLoadingRules(),
		&clientcmd.ConfigOverrides{CurrentContext: os.Getenv(hubContextEnv)},
	)
}

// contextName is the context the clients use, for error messages.
func contextName() string {
	if name := os.Getenv(hubContextEnv); name != "" {
		return name
	}
	raw, err := kubeconfig().RawConfig()
	if err != nil {
		return "(current context)"
	}
	return raw.CurrentContext
}

func restConfig() (*rest.Config, error) {
	config, err := kubeconfig().ClientConfig()
	if err != nil {
		return nil, fmt.Errorf("kube context %q: %w", contextName(), err)
	}
	return config, nil
}

// requireReachable fails within seconds when the cluster does not answer,
// instead of letting a settle loop retry "connection refused" for minutes.
func requireReachable() error {
	config, err := restConfig()
	if err != nil {
		return err
	}
	config = rest.CopyConfig(config)
	config.Timeout = reachTimeout
	kube, err := kubernetes.NewForConfig(config)
	if err != nil {
		return err
	}
	if _, err := kube.Discovery().ServerVersion(); err != nil {
		return fmt.Errorf("cannot reach kube context %q: %w", contextName(), err)
	}
	return nil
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

// The label prometheus-operator puts on the Service governing each Prometheus.
const prometheusServiceSelector = "operated-prometheus=true"

// hubClients are the read-only API clients the Baseline check uses.
type hubClients struct {
	dynamic dynamic.Interface
	kube    kubernetes.Interface
}

func newHubClients() (hubClients, error) {
	dynamicClient, err := newDynamicClient()
	if err != nil {
		return hubClients{}, err
	}
	kube, err := newClientset()
	return hubClients{dynamic: dynamicClient, kube: kube}, err
}

// readHubState lists what the Baseline is evaluated from; it only reads.
func readHubState(ctx context.Context, clients hubClients) (HubState, error) {
	apps, err := readApps(ctx, clients.dynamic)
	if err != nil {
		return HubState{}, fmt.Errorf("listing Argo CD Applications: %w", err)
	}
	alerts, err := readAlerts(ctx, clients.kube)
	if err != nil {
		return HubState{}, fmt.Errorf("reading Prometheus alerts: %w", err)
	}
	pods, err := readStuckPods(ctx, clients.kube)
	if err != nil {
		return HubState{}, fmt.Errorf("listing pods: %w", err)
	}
	return HubState{Apps: apps, Alerts: alerts, StuckPods: pods}, nil
}

func readStuckPods(ctx context.Context, kube kubernetes.Interface) ([]PodState, error) {
	pods, err := kube.CoreV1().Pods(metav1.NamespaceAll).List(ctx, metav1.ListOptions{})
	if err != nil {
		return nil, err
	}
	var stuck []PodState
	for _, pod := range pods.Items {
		if reason, isStuck := stuckReason(pod); isStuck {
			stuck = append(stuck, PodState{Namespace: pod.Namespace, Name: pod.Name, Reason: reason})
		}
	}
	return stuck, nil
}

// stuckReason says why a pod is neither Running nor Completed, if it is.
func stuckReason(pod corev1.Pod) (string, bool) {
	if waiting := firstWaitingReason(pod); waiting != "" {
		return waiting, true
	}
	switch pod.Status.Phase {
	case corev1.PodRunning, corev1.PodSucceeded:
		return "", false
	}
	if pod.Status.Reason != "" {
		return pod.Status.Reason, true
	}
	return string(pod.Status.Phase), true
}

func firstWaitingReason(pod corev1.Pod) string {
	for _, status := range pod.Status.ContainerStatuses {
		if status.State.Waiting != nil {
			return status.State.Waiting.Reason
		}
	}
	return ""
}

func findPrometheus(ctx context.Context, kube kubernetes.Interface) (corev1.Service, error) {
	services, err := kube.CoreV1().Services(metav1.NamespaceAll).
		List(ctx, metav1.ListOptions{LabelSelector: prometheusServiceSelector})
	if err != nil {
		return corev1.Service{}, err
	}
	if len(services.Items) != 1 {
		return corev1.Service{}, fmt.Errorf("want exactly one Service labelled %s, found %d",
			prometheusServiceSelector, len(services.Items))
	}
	return services.Items[0], nil
}

// readAlerts asks Prometheus through the API server's service proxy.
func readAlerts(ctx context.Context, kube kubernetes.Interface) ([]Alert, error) {
	prometheus, err := findPrometheus(ctx, kube)
	if err != nil {
		return nil, err
	}
	body, err := kube.CoreV1().Services(prometheus.Namespace).
		ProxyGet("http", prometheus.Name, prometheus.Spec.Ports[0].Name, "api/v1/alerts", nil).
		DoRaw(ctx)
	if err != nil {
		return nil, fmt.Errorf("%s/%s: %w", prometheus.Namespace, prometheus.Name, err)
	}
	return parseAlerts(body)
}

type alertsResponse struct {
	Data struct {
		Alerts []struct {
			Labels map[string]string `json:"labels"`
			State  string            `json:"state"`
		} `json:"alerts"`
	} `json:"data"`
}

func parseAlerts(body []byte) ([]Alert, error) {
	var response alertsResponse
	if err := json.Unmarshal(body, &response); err != nil {
		return nil, fmt.Errorf("parsing the alerts API response: %w", err)
	}
	alerts := make([]Alert, 0, len(response.Data.Alerts))
	for _, alert := range response.Data.Alerts {
		alerts = append(alerts, Alert{Name: alert.Labels["alertname"], State: alert.State, Labels: alert.Labels})
	}
	return alerts, nil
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
