// Package test checks a live Hub against the Baseline defined in CONTEXT.md.
package test

import "fmt"

// AppState is what the Baseline needs to know about one Argo CD Application.
type AppState struct {
	Namespace, Name, Sync, Health, Message string
}

// HubState is the plain data the Baseline is evaluated from.
type HubState struct {
	Apps []AppState
}

// Verdict says whether the Hub meets the Baseline and, if not, why.
type Verdict struct {
	Met     bool
	Reasons []string
}

// EvaluateBaseline turns a HubState into a Verdict; it never reads the cluster.
func EvaluateBaseline(hub HubState) Verdict {
	reasons := appReasons(hub.Apps)
	return Verdict{Met: len(reasons) == 0, Reasons: reasons}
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
