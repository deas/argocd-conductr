package test

import (
	"testing"

	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

func TestClusters(t *testing.T) {
	RegisterFailHandler(Fail)
	RunSpecs(t, "Cluster Suite")
}

var _ = BeforeSuite(func() {
	if Label("cluster").MatchesLabelFilter(GinkgoLabelFilter()) {
		Expect(requireReachable()).To(Succeed())
	}
})

var _ = AfterSuite(func() {
	By("tearing down the test environment")
})
