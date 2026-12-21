package test

import (
	"context"
	"fmt"

	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	"k8s.io/client-go/kubernetes"

	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

var _ = Describe("Argo Server Deployment", Label("cluster"), func() {
	var clientset *kubernetes.Clientset

	BeforeEach(func() {
		var err error
		clientset, err = newClientset()
		Expect(err).NotTo(HaveOccurred())
	})

	It("should have the desired number of replicas", func() {
		deploymentName := "argo-cd-argocd-server" // the Hub's argo-cd helm release
		namespace := "argocd"

		deployment, err := clientset.AppsV1().Deployments(namespace).Get(context.TODO(), deploymentName, metav1.GetOptions{})
		Expect(err).NotTo(HaveOccurred())

		desiredReplicas := *deployment.Spec.Replicas
		actualReplicas := deployment.Status.ReadyReplicas

		Expect(actualReplicas).To(Equal(desiredReplicas), fmt.Sprintf("Expected %d replicas, but found %d", desiredReplicas, actualReplicas))
	})
})
