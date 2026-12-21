package test

import (
	"context"

	corev1 "k8s.io/api/core/v1"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	"k8s.io/apimachinery/pkg/runtime"
	"k8s.io/client-go/kubernetes/fake"

	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

func operatedPrometheus(namespace string) runtime.Object {
	return &corev1.Service{ObjectMeta: metav1.ObjectMeta{
		Name: "prometheus-operated", Namespace: namespace,
		Labels: map[string]string{"operated-prometheus": "true"},
	}}
}

var _ = Describe("Prometheus discovery", Label("unit"), func() {
	It("finds the one operator-governed Service in any namespace", func() {
		kube := fake.NewClientset(operatedPrometheus("monitoring"))
		service, err := findPrometheus(context.Background(), kube)
		Expect(err).NotTo(HaveOccurred())
		Expect(service.Namespace).To(Equal("monitoring"))
	})

	DescribeTable("fails clearly instead of reading no alerts",
		func(services ...runtime.Object) {
			_, err := findPrometheus(context.Background(), fake.NewClientset(services...))
			Expect(err).To(MatchError(ContainSubstring("want exactly one Service labelled operated-prometheus=true")))
		},
		Entry("when there is none"),
		Entry("when there are two", operatedPrometheus("a"), operatedPrometheus("b")),
	)
})
