package test

import (
	"context"
	"time"

	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

var _ = Describe("Shared Component pins", Label("pins"), func() {
	It("match the sibling's", func(ctx context.Context) {
		list, err := readSharedComponents()
		Expect(err).NotTo(HaveOccurred())
		pins, err := readPinPairs(ctx, list)
		Expect(err).NotTo(HaveOccurred())
		verdict := EvaluateSharedPins(pins, list.Sibling)
		Expect(verdict.Failures).To(BeEmpty())
	}, SpecTimeout(time.Minute))
})
