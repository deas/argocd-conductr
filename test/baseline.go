// Package test checks a live Hub against the Baseline defined in CONTEXT.md.
package test

import (
	"fmt"
	"strings"
)

// AppState is what the Baseline needs to know about one Argo CD Application.
type AppState struct {
	Namespace, Name, Sync, Health, Message string
}

// Alert is one Prometheus alert; only State "firing" counts.
type Alert struct {
	Name, State string
	Labels      map[string]string
}

// PodState is a pod that is neither Running nor Completed, and why.
type PodState struct {
	Namespace, Name, Reason string
}

// HubState is the plain data the Baseline is evaluated from. StuckPods only
// explain a failure; the Baseline is Applications plus alerts.
type HubState struct {
	Apps      []AppState
	Alerts    []Alert
	StuckPods []PodState
}

const allowedAlert = "Watchdog"

// identifyingLabels tell kind noise from a real defect, in report order.
var identifyingLabels = []string{"job", "namespace", "name"}

// Verdict says whether the Hub meets the Baseline and, if not, why.
type Verdict struct {
	Met     bool
	Reasons []string
}

// EvaluateBaseline turns a HubState into a Verdict; it never reads the cluster.
func EvaluateBaseline(hub HubState) Verdict {
	reasons := append(appReasons(hub.Apps), alertReasons(hub.Alerts)...)
	if len(reasons) == 0 {
		return Verdict{Met: true}
	}
	return Verdict{Met: false, Reasons: append(reasons, podEvidence(hub.StuckPods)...)}
}

func appReasons(apps []AppState) []string {
	if len(apps) == 0 {
		return []string{"no Argo CD Applications found: the Hub is empty or not bootstrapped"}
	}
	var reasons []string
	for _, app := range apps {
		if !meetsBaseline(app) {
			reasons = append(reasons, describeApp(app))
		}
	}
	return reasons
}

func meetsBaseline(app AppState) bool {
	return app.Sync == "Synced" && app.Health == "Healthy"
}

func describeApp(app AppState) string {
	state := fmt.Sprintf("Application %s/%s is %s/%s", app.Namespace, app.Name, app.Sync, app.Health)
	if app.Message == "" {
		return state
	}
	return state + ": " + app.Message
}

func alertReasons(alerts []Alert) []string {
	var reasons []string
	watchdogFiring := false
	for _, alert := range firing(alerts) {
		if alert.Name == allowedAlert {
			watchdogFiring = true
			continue
		}
		reasons = append(reasons, describeAlert(alert))
	}
	if !watchdogFiring {
		reasons = append(reasons, "alert Watchdog is not firing: the alerting pipeline is broken")
	}
	return reasons
}

func firing(alerts []Alert) []Alert {
	var result []Alert
	for _, alert := range alerts {
		if alert.State == "firing" {
			result = append(result, alert)
		}
	}
	return result
}

func describeAlert(alert Alert) string {
	var labels []string
	for _, key := range identifyingLabels {
		if value, ok := alert.Labels[key]; ok {
			labels = append(labels, key+"="+value)
		}
	}
	if len(labels) == 0 {
		return fmt.Sprintf("alert %s is firing", alert.Name)
	}
	return fmt.Sprintf("alert %s is firing (%s)", alert.Name, strings.Join(labels, ", "))
}

func podEvidence(pods []PodState) []string {
	var evidence []string
	for _, pod := range pods {
		evidence = append(evidence, fmt.Sprintf("evidence: pod %s/%s is stuck: %s", pod.Namespace, pod.Name, pod.Reason))
	}
	return evidence
}
