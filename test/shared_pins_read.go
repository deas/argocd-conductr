package test

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"

	"sigs.k8s.io/yaml"
)

const sharedComponentsPath = "shared-components.yaml"

type SharedComponents struct {
	Sibling    string            `json:"sibling"`
	SiblingRef string            `json:"siblingRef"`
	Components []SharedComponent `json:"components"`
}

type SharedComponent struct {
	Name    string     `json:"name"`
	Here    PinLocator `json:"here"`
	Sibling PinLocator `json:"sibling"`
}

// Where a pin sits: a file, and a yq expression or a regex whose first
// group is the pin.
type PinLocator struct {
	File  string `json:"file"`
	YQ    string `json:"yq,omitempty"`
	Regex string `json:"regex,omitempty"`
}

func readSharedComponents() (SharedComponents, error) {
	var list SharedComponents
	data, err := os.ReadFile(sharedComponentsPath)
	if err != nil {
		return list, err
	}
	return list, yaml.UnmarshalStrict(data, &list)
}

func readPinPairs(ctx context.Context, list SharedComponents) ([]PinPair, error) {
	pairs := make([]PinPair, 0, len(list.Components))
	for _, component := range list.Components {
		pair, err := readPinPair(ctx, list, component)
		if err != nil {
			return nil, fmt.Errorf("%s: %w", component.Name, err)
		}
		pairs = append(pairs, pair)
	}
	return pairs, nil
}

func readPinPair(ctx context.Context, list SharedComponents, component SharedComponent) (PinPair, error) {
	here, err := readHere(component.Here.File)
	if err != nil {
		return PinPair{}, err
	}
	sibling, err := fetchSibling(ctx, list, component.Sibling.File)
	if err != nil {
		return PinPair{}, err
	}
	herePin, err := findPin(component.Here, here)
	if err != nil {
		return PinPair{}, err
	}
	siblingPin, err := findPin(component.Sibling, sibling)
	return PinPair{Component: component.Name, Here: herePin, Sibling: siblingPin}, err
}

// A missing file is no pin, not an error: the verdict names it.
func readHere(file string) ([]byte, error) {
	data, err := os.ReadFile(filepath.Join(repoRoot, file))
	if errors.Is(err, os.ErrNotExist) {
		return nil, nil
	}
	return data, err
}

func fetchSibling(ctx context.Context, list SharedComponents, file string) ([]byte, error) {
	url := fmt.Sprintf("https://raw.githubusercontent.com/%s/%s/%s", list.Sibling, list.SiblingRef, file)
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
	if err != nil {
		return nil, err
	}
	resp, err := http.DefaultClient.Do(req)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()
	switch resp.StatusCode {
	case http.StatusOK:
		return io.ReadAll(resp.Body)
	case http.StatusNotFound:
		return nil, nil
	}
	return nil, fmt.Errorf("GET %s: %s", url, resp.Status)
}

func findPin(locator PinLocator, content []byte) (string, error) {
	if content == nil {
		return "", nil
	}
	if locator.Regex != "" {
		return findByRegex(locator.Regex, content)
	}
	return findByYQ(locator.YQ, content)
}

func findByRegex(pattern string, content []byte) (string, error) {
	re, err := regexp.Compile(pattern)
	if err != nil {
		return "", err
	}
	match := re.FindSubmatch(content)
	if len(match) < 2 {
		return "", nil
	}
	return string(match[1]), nil
}

func findByYQ(expression string, content []byte) (string, error) {
	cmd := exec.Command("yq", expression, "-")
	cmd.Stdin = bytes.NewReader(content)
	out, err := cmd.Output()
	if err != nil {
		return "", fmt.Errorf("yq %q: %w", expression, err)
	}
	pin := strings.TrimSpace(string(out))
	if pin == "null" {
		return "", nil
	}
	return pin, nil
}
