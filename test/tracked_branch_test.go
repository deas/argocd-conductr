package test

import (
	"errors"
	"os"

	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

var _ = Describe("Tracked-branch pins", Label("unit"), func() {
	It("name the branch being checked, on main and wip", func() {
		branch, err := checkedBranch(os.Getenv, currentGitBranch)
		Expect(err).NotTo(HaveOccurred())
		if !longLivedBranches[branch] {
			Skip("branch " + branch + " is not main or wip: it carries wip's pins on purpose")
		}
		files, err := trackedBranchFiles("..")
		Expect(err).NotTo(HaveOccurred())

		Expect(pinsNotNaming(branch, files)).To(BeEmpty(),
			"on %s these pins name the other branch: a Hub tracking %s would re-point itself (make set-gitops-rev REV=%s)",
			branch, branch, branch)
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

var _ = Describe("The checked branch", Label("unit"), func() {
	gitOn := func(branch string) func() (string, error) {
		return func() (string, error) { return branch, nil }
	}
	envOf := func(vars map[string]string) func(string) string {
		return func(name string) string { return vars[name] }
	}

	DescribeTable("comes from CI first, then the checkout",
		func(vars map[string]string, expected string) {
			Expect(checkedBranch(envOf(vars), gitOn("wip"))).To(Equal(expected))
		},
		Entry("a PR is checked against its target",
			map[string]string{"GITHUB_BASE_REF": "main", "GITHUB_REF_NAME": "42/merge"}, "main"),
		Entry("a push is checked against its branch",
			map[string]string{"GITHUB_BASE_REF": "", "GITHUB_REF_NAME": "main"}, "main"),
		Entry("locally, the checkout's branch", map[string]string{}, "wip"),
	)

	It("fails when git cannot tell", func() {
		_, err := checkedBranch(envOf(nil), func() (string, error) { return "", errors.New("no repo") })
		Expect(err).To(HaveOccurred())
	})
})
