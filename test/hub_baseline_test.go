package test

import (
	"os"
	"strings"
	"time"

	"k8s.io/client-go/dynamic"

	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

const (
	settleTimeoutEnv     = "BASELINE_SETTLE_TIMEOUT"
	defaultSettleTimeout = 20 * time.Minute
	pollInterval         = 15 * time.Second
)

// settleTimeout is how long the Hub gets to reach the Baseline, e.g. BASELINE_SETTLE_TIMEOUT=30m.
func settleTimeout() (time.Duration, error) {
	value, set := os.LookupEnv(settleTimeoutEnv)
	if !set {
		return defaultSettleTimeout, nil
	}
	return time.ParseDuration(value)
}

var _ = Describe("Hub Baseline", Label("cluster"), func() {
	var client dynamic.Interface

	BeforeEach(func() {
		var err error
		client, err = newDynamicClient()
		Expect(err).NotTo(HaveOccurred())
	})

	It("is met: every Application Synced and Healthy", func(ctx SpecContext) {
		timeout, err := settleTimeout()
		Expect(err).NotTo(HaveOccurred(), "invalid %s", settleTimeoutEnv)

		Eventually(func(g Gomega) {
			hub, err := readHubState(ctx, client)
			g.Expect(err).NotTo(HaveOccurred())
			verdict := EvaluateBaseline(hub)
			g.Expect(verdict.Met).To(BeTrue(),
				"the Hub does not meet the Baseline:\n  %s", strings.Join(verdict.Reasons, "\n  "))
		}).WithContext(ctx).WithTimeout(timeout).WithPolling(pollInterval).Should(Succeed())
	}, SpecTimeout(time.Hour))
})
