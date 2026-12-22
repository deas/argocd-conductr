package test

import "fmt"

// A Shared Component's pin on both sides; "" means the pin was not found.
type PinPair struct {
	Component string
	Here      string
	Sibling   string
}

type PinVerdict struct {
	Passed   bool
	Failures []string
}

// EvaluateSharedPins fails every Shared Component whose pin is missing on
// either side or differs between them.
func EvaluateSharedPins(pins []PinPair, sibling string) PinVerdict {
	var failures []string
	for _, pin := range pins {
		if failure := pinFailure(pin, sibling); failure != "" {
			failures = append(failures, failure)
		}
	}
	return PinVerdict{Passed: len(failures) == 0, Failures: failures}
}

func pinFailure(pin PinPair, sibling string) string {
	switch {
	case pin.Here == "":
		return fmt.Sprintf("%s: no pin found here", pin.Component)
	case pin.Sibling == "":
		return fmt.Sprintf("%s: no pin found in %s", pin.Component, sibling)
	case pin.Here != pin.Sibling:
		return fmt.Sprintf("%s: %s here, %s in %s", pin.Component, pin.Here, pin.Sibling, sibling)
	}
	return ""
}
