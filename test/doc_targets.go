package test

import (
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
)

// makeTarget is a target of one Makefile: dir is "" for the root, "tf" for `make -C tf`.
type makeTarget struct {
	dir    string
	target string
}

func (t makeTarget) String() string {
	if t.dir == "" {
		return "make " + t.target
	}
	return "make -C " + t.dir + " " + t.target
}

var (
	documentedTargetLine = regexp.MustCompile(`(?m)^([A-Za-z0-9_.-]+):[^=\n]*##`)
	fencedBlock          = regexp.MustCompile("(?ms)^\\s*```[^\\n]*\\n(.*?)^\\s*```")
	inlineCode           = regexp.MustCompile("`([^`]+)`")
	targetName           = regexp.MustCompile(`^[a-z0-9][a-z0-9_.-]*$`)
	commandSeparators    = map[string]bool{";": true, "&&": true, "||": true, "|": true, "/": true}
)

// documentedTargets returns the targets a Makefile documents with a `## ` help comment.
func documentedTargets(dir, makefile string) map[makeTarget]bool {
	targets := map[makeTarget]bool{}
	for _, match := range documentedTargetLine.FindAllStringSubmatch(makefile, -1) {
		targets[makeTarget{dir: dir, target: match[1]}] = true
	}
	return targets
}

// codeIn returns the Markdown's code: fenced blocks (shell comments dropped) and inline spans.
func codeIn(markdown string) []string {
	code := []string{}
	for _, block := range fencedBlock.FindAllStringSubmatch(markdown, -1) {
		code = append(code, withoutShellComments(block[1]))
	}
	prose := fencedBlock.ReplaceAllString(markdown, "")
	for _, span := range inlineCode.FindAllStringSubmatch(prose, -1) {
		code = append(code, span[1])
	}
	return code
}

func withoutShellComments(block string) string {
	lines := strings.Split(block, "\n")
	for i, line := range lines {
		if at := strings.Index(line, "#"); at >= 0 {
			lines[i] = line[:at]
		}
	}
	return strings.Join(lines, "\n")
}

// mentionedTargets returns every target a `make` invocation in the code names.
func mentionedTargets(code string) []makeTarget {
	tokens := strings.Fields(code)
	mentioned := []makeTarget{}
	for i, token := range tokens {
		if token != "make" {
			continue
		}
		if target, ok := targetAfterMake(tokens[i+1:]); ok {
			mentioned = append(mentioned, target)
		}
	}
	return mentioned
}

// targetAfterMake reads make's arguments: `-C <dir>`, other flags and VAR=value
// assignments are skipped, the first plain word is the target.
func targetAfterMake(args []string) (makeTarget, bool) {
	dir := ""
	for i := 0; i < len(args); i++ {
		arg := args[i]
		switch {
		case commandSeparators[arg]:
			return makeTarget{}, false
		case arg == "-C" && i+1 < len(args):
			dir = args[i+1]
			i++
		case strings.HasPrefix(arg, "-") || strings.Contains(arg, "="):
		default:
			return makeTarget{dir: dir, target: arg}, targetName.MatchString(arg)
		}
	}
	return makeTarget{}, false
}

// undocumentedMentions returns "<doc>: <invocation>" for each mention no Makefile documents.
func undocumentedMentions(docs map[string]string, documented map[makeTarget]bool) []string {
	drift := []string{}
	for doc, markdown := range docs {
		for _, code := range codeIn(markdown) {
			for _, target := range mentionedTargets(code) {
				if !documented[target] {
					drift = append(drift, fmt.Sprintf("%s: %s", doc, target))
				}
			}
		}
	}
	sort.Strings(drift)
	return drift
}

// docsNamingMakeTargets reads the docs that describe the current workflow.
// Plans (docs/plans) and findings (docs/finding-*.md) are dated records that
// may name targets which never existed, so they are left out.
func docsNamingMakeTargets(repoRoot string) (map[string]string, error) {
	topLevelDocs, err := filepath.Glob(filepath.Join(repoRoot, "docs", "*.md"))
	if err != nil {
		return nil, err
	}
	paths := append([]string{
		filepath.Join(repoRoot, "README.md"),
		filepath.Join(repoRoot, "AGENTS.md"),
		filepath.Join(repoRoot, ".github", "copilot-instructions.md"),
	}, withoutFindings(topLevelDocs)...)
	return readFiles(repoRoot, paths)
}

func withoutFindings(paths []string) []string {
	kept := []string{}
	for _, path := range paths {
		if !strings.HasPrefix(filepath.Base(path), "finding-") {
			kept = append(kept, path)
		}
	}
	return kept
}

func readFiles(repoRoot string, paths []string) (map[string]string, error) {
	contents := map[string]string{}
	for _, path := range paths {
		content, err := os.ReadFile(path)
		if err != nil {
			return nil, err
		}
		relative, _ := filepath.Rel(repoRoot, path)
		contents[relative] = string(content)
	}
	return contents, nil
}

// repoMakeTargets returns the documented targets of the root and tf/ Makefiles.
func repoMakeTargets(repoRoot string) (map[makeTarget]bool, error) {
	targets := map[makeTarget]bool{}
	for _, dir := range []string{"", "tf"} {
		makefile, err := os.ReadFile(filepath.Join(repoRoot, dir, "Makefile"))
		if err != nil {
			return nil, err
		}
		for target := range documentedTargets(dir, string(makefile)) {
			targets[target] = true
		}
	}
	return targets, nil
}
