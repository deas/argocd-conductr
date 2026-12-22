package test

import (
	"os"
	"strings"
	"time"

	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

func rehearsalEnv() string {
	return orDefault(os.Getenv("REHEARSAL_ENV"), "kind-helm")
}

var _ = Describe("Sync Rehearsal", Label("rehearsal"), func() {
	It("applies everything the Env's apps deploy the way Argo CD would sync it from scratch", func(ctx SpecContext) {
		env := rehearsalEnv()
		runtimeCRDs, err := readRuntimeCRDs(env)
		Expect(err).NotTo(HaveOccurred(), "reading %s", runtimeCRDsPath(env))

		result, err := rehearse(ctx, env, GinkgoT().TempDir(), GinkgoWriter)
		Expect(err).NotTo(HaveOccurred())

		verdict := EvaluateRehearsal(result, runtimeCRDs)
		AddReportEntry("not checked", strings.Join(verdict.NotChecked, "\n"), ReportEntryVisibilityAlways)
		Expect(verdict.Failures).To(BeEmpty(), "Sync Rehearsal of %s:\n%s", env, strings.Join(verdict.Failures, "\n"))
	}, SpecTimeout(15*time.Minute))
})
