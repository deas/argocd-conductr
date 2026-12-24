package test

import (
	"fmt"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
)

// The one long-lived branch the Hub tracks (ADR 0002). Every branch,
// worktrees included, carries its pins, so a merge never re-points a Hub.
const trackedBranch = "main"

// The Workload Cluster's Gate: everything in its Env reads it, and only it.
const workloadGate = "stage/cluster-prod"

// The Env whose files name the Gate instead of the tracked branch.
const workloadEnv = "envs/workload/"

// A branch pin: a revision or branch line naming main, the retired wip or a
// Gate (stage/*), commented out or not. Chart versions and `rendered` never
// match.
var branchPinLine = regexp.MustCompile(`(?m)^\s*(?:#\s*)?(?:-\s+)?(?:revision|targetRevision|branch):\s*"?(main|wip|stage/[\w-]+)"?\s*$`)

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

// filesUnder splits files into those under dir and the rest.
func filesUnder(dir string, files map[string]string) (under, rest map[string]string) {
	under, rest = map[string]string{}, map[string]string{}
	for file, content := range files {
		if strings.HasPrefix(file, dir) {
			under[file] = content
		} else {
			rest[file] = content
		}
	}
	return under, rest
}

// trackedBranchFiles reads the files that hold the tracked-branch pins
// (envs/**, its app-root template included) and the Kargo Warehouses.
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
