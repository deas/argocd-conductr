package test

import (
	"fmt"
	"sort"
)

// ObjectRef names one rendered object and the Argo CD app that deploys it.
type ObjectRef struct {
	App, Group, Kind, Namespace, Name string
}

// Refusal is an object the API server would not accept, and its message.
type Refusal struct {
	Object  ObjectRef
	Message string
}

// RuntimeCRD is a CRD no render carries because something registers it at
// runtime; Reason says what.
type RuntimeCRD struct {
	Group  string `json:"group"`
	Kind   string `json:"kind"`
	Reason string `json:"reason"`
}

// RehearsalResult is what applying an Env's render produced: the objects the
// API server refused and the CRs whose CRD is in no render.
type RehearsalResult struct {
	Refusals  []Refusal
	Uncovered []ObjectRef
}

// RehearsalVerdict says whether the Env would sync, why not, and which CRs
// went unchecked because their CRD is registered at runtime.
type RehearsalVerdict struct {
	Passed     bool
	Failures   []string
	NotChecked []string
}

// EvaluateRehearsal turns a RehearsalResult into a verdict against the Env's
// runtime-CRD list; it never talks to an API server.
func EvaluateRehearsal(result RehearsalResult, runtimeCRDs []RuntimeCRD) RehearsalVerdict {
	notChecked, unlisted := splitByList(result.Uncovered, runtimeCRDs)
	failures := append(refusalFailures(result.Refusals), unlistedFailures(unlisted)...)
	failures = append(failures, staleEntryFailures(runtimeCRDs, notChecked)...)
	return RehearsalVerdict{Passed: len(failures) == 0, Failures: failures, NotChecked: describeNotChecked(notChecked, runtimeCRDs)}
}

func splitByList(uncovered []ObjectRef, runtimeCRDs []RuntimeCRD) (listed, unlisted []ObjectRef) {
	for _, object := range uncovered {
		if _, ok := findRuntimeCRD(runtimeCRDs, object); ok {
			listed = append(listed, object)
		} else {
			unlisted = append(unlisted, object)
		}
	}
	return listed, unlisted
}

func findRuntimeCRD(runtimeCRDs []RuntimeCRD, object ObjectRef) (RuntimeCRD, bool) {
	for _, crd := range runtimeCRDs {
		if crd.Group == object.Group && crd.Kind == object.Kind {
			return crd, true
		}
	}
	return RuntimeCRD{}, false
}

func refusalFailures(refusals []Refusal) []string {
	var failures []string
	for _, refusal := range refusals {
		failures = append(failures, fmt.Sprintf("%s refused: %s", describeObject(refusal.Object), refusal.Message))
	}
	return failures
}

func unlistedFailures(unlisted []ObjectRef) []string {
	var failures []string
	for _, object := range unlisted {
		failures = append(failures, fmt.Sprintf("%s has no CRD in any render and %s is not on the runtime-CRD list",
			describeObject(object), groupKind(object.Group, object.Kind)))
	}
	return failures
}

func staleEntryFailures(runtimeCRDs []RuntimeCRD, used []ObjectRef) []string {
	var failures []string
	for _, crd := range runtimeCRDs {
		if !usedBy(crd, used) {
			failures = append(failures, fmt.Sprintf("runtime-CRD list names %s, but no CR without a rendered CRD uses it",
				groupKind(crd.Group, crd.Kind)))
		}
	}
	return failures
}

func usedBy(crd RuntimeCRD, objects []ObjectRef) bool {
	for _, object := range objects {
		if crd.Group == object.Group && crd.Kind == object.Kind {
			return true
		}
	}
	return false
}

func describeNotChecked(objects []ObjectRef, runtimeCRDs []RuntimeCRD) []string {
	var notChecked []string
	for _, object := range objects {
		crd, _ := findRuntimeCRD(runtimeCRDs, object)
		notChecked = append(notChecked, fmt.Sprintf("%s not checked: %s", describeObject(object), crd.Reason))
	}
	sort.Strings(notChecked)
	return notChecked
}

func describeObject(object ObjectRef) string {
	name := object.Name
	if object.Namespace != "" {
		name = object.Namespace + "/" + name
	}
	return fmt.Sprintf("app %s: %s %s", object.App, groupKind(object.Group, object.Kind), name)
}

func groupKind(group, kind string) string {
	if group == "" {
		return kind
	}
	return group + "/" + kind
}
