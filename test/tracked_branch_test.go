package test

import (
	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

var _ = Describe("Tracked-branch pins", Label("unit"), func() {
	files, err := trackedBranchFiles("..")
	workload, hub := filesUnder(workloadEnv, files)

	It("name main outside the Workload Cluster's Env, on every branch", func() {
		Expect(err).NotTo(HaveOccurred())
		Expect(pinsNotNaming(trackedBranch, hub)).To(BeEmpty(),
			"these pins name another branch than %s: a Hub tracking %s would re-point itself (ADR 0002)",
			trackedBranch, trackedBranch)
	})

	It("name only the Gate in the Workload Cluster's Env", func() {
		Expect(err).NotTo(HaveOccurred())
		Expect(workload).NotTo(BeEmpty())
		Expect(pinsNotNaming(workloadGate, workload)).To(BeEmpty(),
			"the Workload Cluster must read only its Gate %s, its control plane included (ADR 0002)", workloadGate)
	})
})

var _ = Describe("Branch pins in a file", Label("unit"), func() {
	content := "spec:\n" +
		"  source:\n" +
		"    targetRevision: wip\n" +
		"      - revision: \"main\"\n" +
		"        chartVersion: 1.2.3\n" +
		"    targetRevision: rendered\n" +
		"    targetRevision: stage/cluster-test\n" +
		"    targetRevision: 9.0.1\n" +
		"  - git:\n" +
		"      branch: wip\n" +
		"    targetRevision: '{{ .targetRevision }}'\n" +
		"    # targetRevision: wip\n"

	It("are revision, targetRevision and branch lines naming main, wip or a Gate, commented out too", func() {
		Expect(branchPinsIn("f.yaml", content)).To(Equal([]branchPin{
			{file: "f.yaml", line: 3, branch: "wip"},
			{file: "f.yaml", line: 4, branch: "main"},
			{file: "f.yaml", line: 7, branch: "stage/cluster-test"},
			{file: "f.yaml", line: 10, branch: "wip"},
			{file: "f.yaml", line: 12, branch: "wip"},
		}))
	})

	It("that name the other branch are reported with file and line", func() {
		files := map[string]string{"envs/a.yaml": content, "envs/b.yaml": "targetRevision: main\n"}

		Expect(pinsNotNaming("main", files)).To(Equal([]string{
			"envs/a.yaml:10 names wip",
			"envs/a.yaml:12 names wip",
			"envs/a.yaml:3 names wip",
			"envs/a.yaml:7 names stage/cluster-test",
		}))
		Expect(pinsNotNaming("wip", files)).To(Equal([]string{
			"envs/a.yaml:4 names main",
			"envs/a.yaml:7 names stage/cluster-test",
			"envs/b.yaml:1 names main",
		}))
	})

	It("are split by the Env they are in", func() {
		files := map[string]string{"envs/workload/a.yaml": "x", "envs/kind-helm/b.yaml": "y"}

		workload, rest := filesUnder("envs/workload/", files)
		Expect(workload).To(Equal(map[string]string{"envs/workload/a.yaml": "x"}))
		Expect(rest).To(Equal(map[string]string{"envs/kind-helm/b.yaml": "y"}))
	})
})
