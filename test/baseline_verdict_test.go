package test

import (
	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

func healthyApp(name string) AppState {
	return AppState{Namespace: "argocd", Name: name, Sync: "Synced", Health: "Healthy"}
}

var watchdog = Alert{Name: "Watchdog", State: "firing"}

func appsOnly(apps ...AppState) HubState {
	return HubState{Apps: apps, Alerts: []Alert{watchdog}}
}

func alertsOnly(alerts ...Alert) HubState {
	return HubState{Apps: []AppState{healthyApp("root")}, Alerts: alerts}
}

var stuckPod = PodState{Namespace: "loki", Name: "loki-0", Reason: "ImagePullBackOff"}

var _ = Describe("Baseline verdict", Label("unit"), func() {
	DescribeTable("evaluates the Hub",
		func(hub HubState, met bool, reasons []string) {
			verdict := EvaluateBaseline(hub)
			Expect(verdict.Met).To(Equal(met))
			Expect(verdict.Reasons).To(Equal(reasons))
		},
		Entry("all Synced and Healthy, only Watchdog firing is met",
			appsOnly(healthyApp("root"), healthyApp("cilium")), true, []string(nil)),
		Entry("an OutOfSync Application is named",
			appsOnly(healthyApp("root"),
				AppState{Namespace: "argocd", Name: "cilium", Sync: "OutOfSync", Health: "Healthy"}),
			false, []string{"Application argocd/cilium is OutOfSync/Healthy"}),
		Entry("a Degraded Application is named with its message",
			appsOnly(AppState{Namespace: "argocd", Name: "loki", Sync: "Synced", Health: "Degraded",
				Message: "Deployment has timed out progressing"}),
			false, []string{"Application argocd/loki is Synced/Degraded: Deployment has timed out progressing"}),
		Entry("zero Applications is not met",
			appsOnly(), false, []string{"no Argo CD Applications found: the Hub is empty or not bootstrapped"}),
		Entry("another firing alert is named with its labels",
			alertsOnly(watchdog, Alert{Name: "ArgoCDAppOutOfSync", State: "firing",
				Labels: map[string]string{"job": "argocd-metrics", "namespace": "argocd", "name": "cilium", "severity": "warning"}}),
			false, []string{"alert ArgoCDAppOutOfSync is firing (job=argocd-metrics, namespace=argocd, name=cilium)"}),
		Entry("pending alerts are ignored",
			alertsOnly(watchdog, Alert{Name: "TargetDown", State: "pending"}), true, []string(nil)),
		Entry("a missing Watchdog is not met",
			alertsOnly(), false, []string{"alert Watchdog is not firing: the alerting pipeline is broken"}),
		Entry("a stuck pod alone does not fail a met Baseline",
			HubState{Apps: []AppState{healthyApp("root")}, Alerts: []Alert{watchdog}, StuckPods: []PodState{stuckPod}},
			true, []string(nil)),
		Entry("stuck pods are listed as evidence when not met",
			HubState{Apps: []AppState{{Namespace: "argocd", Name: "loki", Sync: "Synced", Health: "Progressing"}},
				Alerts: []Alert{watchdog}, StuckPods: []PodState{stuckPod}},
			false, []string{"Application argocd/loki is Synced/Progressing", "evidence: pod loki/loki-0 is stuck: ImagePullBackOff"}),
	)
})
