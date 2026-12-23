package test

import (
	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

var _ = Describe("Make targets named in the docs", Label("unit"), func() {
	It("exist as documented targets of the root or tf/ Makefile", func() {
		documented, err := repoMakeTargets("..")
		Expect(err).NotTo(HaveOccurred())
		docs, err := docsNamingMakeTargets("..")
		Expect(err).NotTo(HaveOccurred())

		Expect(undocumentedMentions(docs, documented)).To(BeEmpty(),
			"these docs name make targets that no Makefile documents with ##")
	})
})

var _ = Describe("Documented make targets", Label("unit"), func() {
	makefile := "VAR ?= x\n" +
		"help:  ## Display this help\n" +
		"test-prom-rules: target ## Unit test\n" +
		"internal:\n" +
		"target:\n" +
		"\tmkdir -p target\n"

	It("are the targets with a ## help comment", func() {
		Expect(documentedTargets("", makefile)).To(Equal(map[makeTarget]bool{
			{target: "help"}:            true,
			{target: "test-prom-rules"}: true,
		}))
	})

	It("carry the Makefile's directory", func() {
		Expect(documentedTargets("tf", "apply: ## Reconcile\n")).To(HaveKey(makeTarget{dir: "tf", target: "apply"}))
	})
})

var _ = Describe("Make targets mentioned in code", Label("unit"), func() {
	DescribeTable("reads the target of each make invocation",
		func(code string, expected []makeTarget) {
			Expect(mentionedTargets(code)).To(Equal(expected))
		},
		Entry("a plain target", "make cluster-up", []makeTarget{{target: "cluster-up"}}),
		Entry("variables after the target", "make cluster-down CLUSTER=olm",
			[]makeTarget{{target: "cluster-down"}}),
		Entry("a variable before make", "BASELINE_SETTLE_TIMEOUT=30m make test", []makeTarget{{target: "test"}}),
		Entry("a flag before the target", "make -n cluster-up", []makeTarget{{target: "cluster-up"}}),
		Entry("the tf Makefile", "make -C tf repick-argocd-port",
			[]makeTarget{{dir: "tf", target: "repick-argocd-port"}}),
		Entry("bare make lists targets", "make", []makeTarget{}),
		Entry("make with only a flag", "make -n", []makeTarget{}),
		Entry("a placeholder is not a target", "make <target>", []makeTarget{}),
		Entry("two invocations", "make kargo-setup / make kargo-cluster-demo",
			[]makeTarget{{target: "kargo-setup"}, {target: "kargo-cluster-demo"}}),
		Entry("a word containing make is not make", "cmake build", []makeTarget{}),
	)
})

var _ = Describe("Code in Markdown", Label("unit"), func() {
	It("is inline spans, including ones that wrap a line, and fenced blocks", func() {
		markdown := "Run `make -C tf\n  apply` first.\n\n" +
			"```sh\nmake cluster-up   # make it public\n```\n\n" +
			"Make it public and push.\n"

		code := codeIn(markdown)

		Expect(code).To(HaveLen(2))
		Expect(mentionedTargets(code[0])).To(Equal([]makeTarget{{target: "cluster-up"}}))
		Expect(mentionedTargets(code[1])).To(Equal([]makeTarget{{dir: "tf", target: "apply"}}))
	})
})

var _ = Describe("Undocumented mentions", Label("unit"), func() {
	documented := map[makeTarget]bool{{target: "cluster-up"}: true, {dir: "tf", target: "apply"}: true}

	It("name the doc and the invocation", func() {
		docs := map[string]string{"README.md": "`make cluster-up`, `make cluster-gone`, `make -C tf apply`"}

		Expect(undocumentedMentions(docs, documented)).To(Equal([]string{"README.md: make cluster-gone"}))
	})

	It("tell the tf Makefile from the root one", func() {
		docs := map[string]string{"AGENTS.md": "`make apply`"}

		Expect(undocumentedMentions(docs, documented)).To(Equal([]string{"AGENTS.md: make apply"}))
	})
})
