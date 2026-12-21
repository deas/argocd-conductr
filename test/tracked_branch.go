package test

import (
	"fmt"
	"os/exec"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
)

// The long-lived branches a cluster can track; Lanes inherit wip's pins.
var longLivedBranches = map[string]bool{"main": true, "wip": true}

// A tracked-branch pin: a revision or branch line whose value is a long-lived
// branch, commented out or not (make set-gitops-rev moves both). Chart
// versions, `rendered` and `stage/*` never match.
var branchPinLine = regexp.MustCompile(`(?m)^\s*(?:#\s*)?(?:-\s+)?(?:revision|targetRevision|branch):\s*"?(main|wip)"?\s*$`)

// branchPin is one pin: where it is and the branch it names.
type branchPin struct {
	file   string
	line   int
	branch string
}

func (p branchPin) String() string {
	return fmt.Sprintf("%s:%d names %s", p.file, p.line, p.branch)
}

// branchPinsIn returns the tracked-branch pins in one file's content.
func branchPinsIn(file, content string) []branchPin {
	pins := []branchPin{}
	for i, line := range strings.Split(content, "\n") {
		if match := branchPinLine.FindStringSubmatch(line); match != nil {
			pins = append(pins, branchPin{file: file, line: i + 1, branch: match[1]})
		}
	}
	return pins
}

// pinsNotNaming returns the pins, across files, that name another branch than branch.
func pinsNotNaming(branch string, files map[string]string) []string {
	stray := []string{}
	for file, content := range files {
		for _, pin := range branchPinsIn(file, content) {
			if pin.branch != branch {
				stray = append(stray, pin.String())
			}
		}
	}
	sort.Strings(stray)
	return stray
}

// checkedBranch is the branch whose pins the content must carry: a PR's
// target in CI, the pushed branch in CI, else the checkout's branch.
func checkedBranch(getenv func(string) string, gitBranch func() (string, error)) (string, error) {
	for _, name := range []string{"GITHUB_BASE_REF", "GITHUB_REF_NAME"} {
		if value := getenv(name); value != "" {
			return value, nil
		}
	}
	return gitBranch()
}

func currentGitBranch() (string, error) {
	out, err := exec.Command("git", "rev-parse", "--abbrev-ref", "HEAD").Output()
	if err != nil {
		return "", fmt.Errorf("git rev-parse: %w", err)
	}
	return strings.TrimSpace(string(out)), nil
}

// trackedBranchFiles reads the files that hold the pins `make set-gitops-rev`
// moves (envs/**, its app-root template included) and the Kargo Warehouses.
func trackedBranchFiles(root string) (map[string]string, error) {
	paths, err := filepath.Glob(filepath.Join(root, "envs", "*", "*.yaml"))
	if err != nil {
		return nil, err
	}
	paths = append(paths,
		filepath.Join(root, "envs", "app-root.tmpl.yaml"),
		filepath.Join(root, "assets", "kargo", "manifest-kargo.yaml"))
	return readFiles(root, paths)
}
