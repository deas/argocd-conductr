package test

import (
	corev1 "k8s.io/api/core/v1"

	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
)

func podWith(phase corev1.PodPhase, reason string, waiting ...string) corev1.Pod {
	statuses := make([]corev1.ContainerStatus, 0, len(waiting))
	for _, waitingReason := range waiting {
		statuses = append(statuses, corev1.ContainerStatus{
			State: corev1.ContainerState{Waiting: &corev1.ContainerStateWaiting{Reason: waitingReason}},
		})
	}
	return corev1.Pod{Status: corev1.PodStatus{Phase: phase, Reason: reason, ContainerStatuses: statuses}}
}

var _ = Describe("Stuck pod reason", Label("unit"), func() {
	DescribeTable("classifies a pod",
		func(pod corev1.Pod, stuck bool, reason string) {
			gotReason, gotStuck := stuckReason(pod)
			Expect(gotStuck).To(Equal(stuck))
			Expect(gotReason).To(Equal(reason))
		},
		Entry("Running is fine", podWith(corev1.PodRunning, ""), false, ""),
		Entry("Completed is fine", podWith(corev1.PodSucceeded, ""), false, ""),
		Entry("Running in CrashLoopBackOff is stuck",
			podWith(corev1.PodRunning, "", "CrashLoopBackOff"), true, "CrashLoopBackOff"),
		Entry("Pending on an image pull names the pull",
			podWith(corev1.PodPending, "", "ImagePullBackOff"), true, "ImagePullBackOff"),
		Entry("Pending with no container yet is Pending", podWith(corev1.PodPending, ""), true, "Pending"),
		Entry("Failed names the pod's reason", podWith(corev1.PodFailed, "Evicted"), true, "Evicted"),
	)
})
