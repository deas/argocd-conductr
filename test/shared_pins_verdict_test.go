package test

import (
	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

var _ = Describe("Shared Component pins verdict", Label("unit"), func() {
	DescribeTable("compares each pin on both sides",
		func(pins []PinPair, verdict PinVerdict) {
			Expect(EvaluateSharedPins(pins, "deas/flux-conductr")).To(Equal(verdict))
		},
		Entry("no components passes", nil, PinVerdict{Passed: true}),
		Entry("equal pins pass",
			[]PinPair{{Component: "cilium", Here: "1.20.6", Sibling: "1.20.6"}},
			PinVerdict{Passed: true}),
		Entry("different pins fail with both versions",
			[]PinPair{{Component: "cilium", Here: "1.20.6", Sibling: "1.20.5"}},
			PinVerdict{Failures: []string{"cilium: 1.20.6 here, 1.20.5 in deas/flux-conductr"}}),
		Entry("a pin gone here fails",
			[]PinPair{{Component: "Gitea", Sibling: "12.7.0"}},
			PinVerdict{Failures: []string{"Gitea: no pin found here"}}),
		Entry("a pin gone in the sibling fails",
			[]PinPair{{Component: "Gitea", Here: "12.7.0"}},
			PinVerdict{Failures: []string{"Gitea: no pin found in deas/flux-conductr"}}),
		Entry("every failing component is reported",
			[]PinPair{
				{Component: "cilium", Here: "1.20.6", Sibling: "1.20.6"},
				{Component: "metrics-server", Here: "3.14.0", Sibling: "3.13.0"},
				{Component: "Gitea"},
			},
			PinVerdict{Failures: []string{
				"metrics-server: 3.14.0 here, 3.13.0 in deas/flux-conductr",
				"Gitea: no pin found here",
			}}),
	)
})
