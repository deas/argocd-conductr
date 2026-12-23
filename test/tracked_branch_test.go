package test

import (
	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

var _ = Describe("Tracked-branch pins", Label("unit"), func() {
	It("name main, on every branch", func() {
		files, err := trackedBranchFiles("..")
		Expect(err).NotTo(HaveOccurred())

		Expect(pinsNotNaming(trackedBranch, files)).To(BeEmpty(),
			"these pins name another branch than %s: a Hub tracking %s would re-point itself (ADR 0002)",
			trackedBranch, trackedBranch)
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

	It("are revision, targetRevision and branch lines naming main or wip, commented out too", func() {
		Expect(branchPinsIn("f.yaml", content)).To(Equal([]branchPin{
			{file: "f.yaml", line: 3, branch: "wip"},
			{file: "f.yaml", line: 4, branch: "main"},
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
		}))
		Expect(pinsNotNaming("wip", files)).To(Equal([]string{
			"envs/a.yaml:4 names main",
			"envs/b.yaml:1 names main",
		}))
	})
})
