package main

import (
	"bufio"
	"encoding/json/v2"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"time"
)

var (
	versionRe = regexp.MustCompile(`(?m)^\s*version\s+"([^"]*)"`)
	dualRe    = regexp.MustCompile(`(?m)^\s*sha256\s+arm:\s*"([^"]*)",\s*\n\s*intel:\s*"([^"]*)"`)
	singleRe  = regexp.MustCompile(`(?m)^\s*sha256\s+"([^"]*)"`)
	// tag 前缀，如 v1.2.3、macos-v0.10.4 中的 "v"、"macos-v"
	tagPrefixRe = regexp.MustCompile(`^[^\d]*`)

	// 字符串优先级（越低越旧）
	versionOrder = map[string]int{"preview": 0, "alpha": 1, "beta": 2, "rc": 3, "": 4}

	httpClient = &http.Client{
		Timeout: 10 * time.Second,
		Transport: &http.Transport{
			MaxIdleConns:        100,
			MaxIdleConnsPerHost: 20,
			IdleConnTimeout:     90 * time.Second,
		},
	}
	BEARER_TOKEN = os.Getenv("GITHUB_TOKEN")
)

type (
	jsonObject = map[string]any

	version struct {
		v                      string
		appleName, appleSha256 string
		intelName, intelSha256 string
	}
	Row struct {
		RB           string `json:"rb"`
		APP          string `json:"app"`
		AppleSilicon string `json:"appleSilicon"`
		Intel        string `json:"intel"`
	}
)

func ReadLines(path string) ([]string, error) {
	file, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	defer file.Close()

	var lines []string
	scanner := bufio.NewScanner(file)
	for scanner.Scan() {
		lines = append(lines, scanner.Text())
	}
	return lines, scanner.Err()
}

// main scripts目录外执行
func main() {
	cur, _ := os.Getwd()
	if strings.Contains(cur, "scripts") {
		cur = filepath.Join(cur, "..")
		os.Chdir(cur)
	}
	cur, _ = filepath.Abs(cur)
	lines, err := ReadLines(filepath.Join(cur, "README.md"))
	if err != nil {
		fmt.Printf("读取 README.md 失败: %v\n", err)
		return
	}
	from, to := -1, -1
	for i, line := range lines {
		if line == "Actions自动更新:" {
			from = i + 1
			continue
		}
		if from > 0 {
			nline := strings.TrimSpace(line)
			if nline == "" || nline[0] != '|' {
				break
			}
			to = i
		}
	}
	if from < 0 || to < from {
		fmt.Println("README.md 中未找到 “Actions自动更新:” 表格")
		return
	}
	rows := parseMarkdownTable(lines[from : to+1])
	if len(rows) == 0 {
		fmt.Println("README.md 的更新表格为空")
		return
	}
	for _, row := range rows {
		fmt.Println(strings.Repeat("-", 80))
		aaa(filepath.Join(cur, row.RB), row)
	}
}

func aaa(rbPath string, row Row) {
	lines, err := ReadLines(rbPath)
	if err != nil {
		fmt.Printf("%-40s 读取rb文件失败: 文件: %v 错误: %v\n", row.APP, rbPath, err)
		return
	}
	curVersion := ""
	for _, line := range lines {
		if strings.Contains(line, "version ") {
			matches := versionRe.FindStringSubmatch(line)
			if len(matches) >= 2 {
				curVersion = matches[1]
			}
		}
	}
	if curVersion == "" {
		fmt.Printf("%-40s 当前版本获取失败\n", row.APP)
		return
	}
	_url := fmt.Sprintf("https://api.github.com/repos/%s/releases/latest", row.APP)
	req, err := http.NewRequest(http.MethodGet, _url, nil)
	if err != nil {
		return
	}
	if BEARER_TOKEN != "" {
		req.Header.Set("Authorization", "Bearer "+BEARER_TOKEN)
	}

	resp, err := httpClient.Do(req)
	if err != nil {
		fmt.Printf("%-40s 请求 github api 失败: %v\n", row.APP, err)
		return
	}
	defer resp.Body.Close()
	if resp.StatusCode/100 != 2 {
		fmt.Printf("%-40s 请求 github api 失败: HTTP %s（可能触发限流）\n", row.APP, resp.Status)
		return
	}
	body, err := io.ReadAll(resp.Body)
	if err != nil {
		fmt.Printf("%-40s 读取 github api 响应失败: %v\n", row.APP, err)
		return
	}
	var latest jsonObject
	if err := json.Unmarshal(body, &latest); err != nil {
		fmt.Printf("%-40s 解析 github api 响应失败: %v\n", row.APP, err)
		return
	}
	rawTag, _ := latest["tag_name"].(string)
	tagName := normalizeVersion(rawTag)
	fmt.Printf("%-40s 更新: %-5v 当前版本: %-15s 最新版本: %-15s\n", row.APP, curVersion == tagName, curVersion, tagName)
	if tagName == "" || !compareVersion(curVersion, tagName) {
		return
	}

	assets, ok := latest["assets"].([]any)
	if !ok {
		fmt.Printf("%-40s 最新版本 %s 缺少 assets 信息\n", row.APP, rawTag)
		return
	}

	v := version{
		v:         tagName,
		appleName: strings.ReplaceAll(row.AppleSilicon, "#{VERSION}", tagName),
		intelName: strings.ReplaceAll(row.Intel, "#{VERSION}", tagName),
	}
	var downloadUrls []string
	for _, asset := range assets {
		// 已找全
		if v.appleSha256 != "" && v.intelSha256 != "" {
			break
		}
		aa, ok := asset.(jsonObject)
		if !ok {
			continue
		}
		labelName, name := "", ""
		if s, ok := aa["label"].(string); ok {
			labelName = s
		}
		if s, ok := aa["name"].(string); ok {
			name = s
		}
		if labelName == "" && name == "" {
			continue
		}
		sha256, _ := aa["digest"].(string)
		sha256 = strings.TrimPrefix(sha256, "sha256:")
		if sha256 == "" {
			continue
		}

		browserDownloadUrl, _ := aa["browser_download_url"].(string)
		if labelName == v.appleName || name == v.appleName {
			v.appleSha256 = sha256
			downloadUrls = append(downloadUrls, browserDownloadUrl)
		}
		if labelName == v.intelName || name == v.intelName {
			v.intelSha256 = sha256
			downloadUrls = append(downloadUrls, browserDownloadUrl)
		}
	}

	replaceVersionAndSHA256(rbPath, v)

	slices.Sort(downloadUrls)
	downloadUrls = slices.Compact(downloadUrls)
	fmt.Println(downloadUrls)
}

// normalizeVersion 去掉 tag 的前缀，v1.2.3 和 macos-v0.10.4 都归一化成 1.2.3、0.10.4
func normalizeVersion(tag string) string {
	tag = strings.TrimSpace(tag)
	if tag == "" {
		return ""
	}
	if m := tagPrefixRe.FindStringIndex(tag); m != nil && m[1] > 0 {
		tag = tag[m[1]:]
	}
	return tag
}

func replaceVersionAndSHA256(rbPath string, v version) error {
	data, err := os.ReadFile(rbPath)
	if err != nil {
		return err
	}
	text := string(data)

	// 1️⃣ version
	text = versionRe.ReplaceAllString(text, fmt.Sprintf(`  version "%s"`, v.v))
	// 2️⃣ arm + intel sha256（✅ 用双引号）
	text = dualRe.ReplaceAllString(text, fmt.Sprintf("  sha256 arm:   \"%s\",\n         intel: \"%s\"", v.appleSha256, v.intelSha256))
	// 3️⃣ 单平台 sha256（兜底）
	text = singleRe.ReplaceAllString(text, fmt.Sprintf("  sha256 \"%s\"", v.appleSha256))

	return os.WriteFile(rbPath, []byte(text), 0644)
}

func parseMarkdownTable(lines []string) (r []Row) {
	for i, line := range lines {
		if i <= 1 || line == "" || strings.Contains(line, ":--") {
			continue
		}

		line = strings.Trim(line, "|")
		parts := strings.Split(line, "|")
		if len(parts) < 4 {
			continue
		}
		row := Row{
			RB:           strings.TrimSpace(parts[0]),
			APP:          strings.TrimSpace(parts[1]),
			AppleSilicon: strings.TrimSpace(parts[2]),
			Intel:        strings.TrimSpace(parts[3]),
		}
		r = append(r, row)
	}

	return r
}

func compareVersion(old, now string) bool {
	oparts, nparts := strings.Split(old, "."), strings.Split(now, ".")
	maxLen := max(len(oparts), len(nparts))
	for i := range maxLen {
		ov, nv := partValue(oparts, i), partValue(nparts, i)
		if ov == nv {
			continue
		}
		return nv > ov
	}
	return false
}
func partValue(parts []string, idx int) int {
	if idx < 0 || idx >= len(parts) {
		return 0
	}
	s := parts[idx]
	if num, err := strconv.Atoi(s); err == nil {
		return num
	}
	if v, ok := versionOrder[strings.ToLower(s)]; ok {
		return v
	}
	return 100 + int(s[0])
}

// setOutput 写GITHUB_OUTPUT
func setOutput(key, value string) error {
	outputFile := os.Getenv("GITHUB_OUTPUT")
	if outputFile == "" {
		return fmt.Errorf("GITHUB_OUTPUT environment variable not set")
	}

	f, err := os.OpenFile(outputFile, os.O_APPEND|os.O_CREATE|os.O_WRONLY, 0644)
	if err != nil {
		return err
	}
	defer f.Close()

	_, err = fmt.Fprintf(f, "%s=%s\n", key, value)
	return err
}
