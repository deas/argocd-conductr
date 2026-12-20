package test

import (
	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

func healthyApp(name string) AppState {
	return AppState{Namespace: "argocd", Name: name, Sync: "Synced", Health: "Healthy"}
}

var _ = Describe("Baseline verdict", Label("unit"), func() {
	DescribeTable("over Applications",
		func(apps []AppState, met bool, reasons []string) {
			verdict := EvaluateBaseline(HubState{Apps: apps})
			Expect(verdict.Met).To(Equal(met))
			Expect(verdict.Reasons).To(Equal(reasons))
		},
		Entry("all Synced and Healthy is met",
			[]AppState{healthyApp("root"), healthyApp("cilium")}, true, []string(nil)),
		Entry("an OutOfSync Application is named",
			[]AppState{healthyApp("root"),
				{Namespace: "argocd", Name: "cilium", Sync: "OutOfSync", Health: "Healthy"}},
			false, []string{"Application argocd/cilium is OutOfSync/Healthy"}),
		Entry("a Degraded Application is named with its message",
			[]AppState{{Namespace: "argocd", Name: "loki", Sync: "Synced", Health: "Degraded",
				Message: "Deployment has timed out progressing"}},
			false, []string{"Application argocd/loki is Synced/Degraded: Deployment has timed out progressing"}),
		Entry("zero Applications is not met",
			[]AppState{}, false, []string{"no Argo CD Applications found: the Hub is empty or not bootstrapped"}),
	)
})
