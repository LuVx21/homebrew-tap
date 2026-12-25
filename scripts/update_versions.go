package main

import (
	"cmp"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json/v2"
	"flag"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"time"
	"unicode"
)

// ===== 包级变量 =====
var (
	// cask 字段与校验正则
	versionRe = regexp.MustCompile(`(?m)^[ \t]*version[ \t]+["']([^"']*)["']`)
	dualRe    = regexp.MustCompile(`(?m)^([ \t]*)sha256[ \t]+arm:[ \t]*["'][^"']*["'],(?:[ \t]*\r?\n[ \t]*|[ \t]+)intel:[ \t]*["'][^"']*["']`)
	singleRe  = regexp.MustCompile(`(?m)^[ \t]*sha256[ \t]+["'][^"']*["']`)
	shaLineRe = regexp.MustCompile(`(?m)^[ \t]*sha256[ \t]`)
	shaHashRe = regexp.MustCompile(`(?i)\b[0-9a-f]{64}\b`)
	// sha256 定义后续的平台条目（如 arm64_linux/x86_64_linux），出现即视为不支持的格式
	// 兼容 `key: "..."` 与 `:key => "..."` 两种 Ruby 哈希写法，避免漏判后残留旧哈希
	shaExtraRe    = regexp.MustCompile(`^[ \t]*,?[ \t]*:?[A-Za-z0-9_]+[ \t]*(?::|=>)[ \t]*["']`)
	archRe        = regexp.MustCompile(`(?m)^[ \t]*arch[ \t]+arm:[ \t]*["']([^"']*)["'],[ \t]*intel:[ \t]*["']([^"']*)["']`)
	urlRe         = regexp.MustCompile(`(?m)^[ \t]*url[ \t]+(?:"(https?://[^"]+)"|'(https?://[^']+)')`)
	homepageRe    = regexp.MustCompile(`(?m)^[ \t]*homepage[ \t]+(?:"(https?://[^"]+)"|'(https?://[^']+)')`)
	metaRe        = regexp.MustCompile(`(?m)^[ \t]*#[ \t]*auto-update:[ \t]*([^\r\n]*)\r?$`)
	metaEqSpaceRe = regexp.MustCompile(`\s*=\s*`)
	onArchRe      = regexp.MustCompile(`(?m)^[ \t]*on_(?:arm|intel)\b.*\bdo\b`)

	// 仓库与版本号格式正则
	// 只认独立域名 github.com（前面不能紧跟字母数字或 . _ -），避免把 notgithub.com、not-github.com 之类误当仓库地址
	ghRepoRe    = regexp.MustCompile(`(?:^|[^A-Za-z0-9._-])github\.com/([A-Za-z0-9][A-Za-z0-9._-]*)/([A-Za-z0-9._-]+)`)
	validRepoRe = regexp.MustCompile(`^[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9._-]+$`)
	tagPrefixRe = regexp.MustCompile(`^[^\d]*`)
	// 日期版本：4 位年份 + 月/日（2026-12-25、2026-07-09.1、2026-07-09-1 等），避免普通 1-2 版本被误当日期
	dateVersionRe = regexp.MustCompile(`^\d{4}-\d{1,2}(?:-\d{1,2})+(?:\.\d+)*$`)
	// 日期版本带预发布后缀（如 2026-07-10-rc1、2026-07-09.1-beta.2）：捕获前缀日期部分与后缀
	datePreRe = regexp.MustCompile(`^(\d{4}-\d{1,2}(?:-\d{1,2})+(?:\.\d+)*)-(.*)$`)
	// 写入 cask 的版本号只允许安全字符（字母数字段，以 . _ + - 分隔），防止上游 tag 携带引号/分号注入或空段
	versionTagRe = regexp.MustCompile(`^[0-9A-Za-z]+(?:[._+-][0-9A-Za-z]+)*$`)

	// 预发布标识优先级：未知标识按最低级处理（早于 alpha），正式版（""）最高，与 SemVer 语义一致
	qualRank = map[string]int{"dev": 0, "snapshot": 0, "nightly": 0, "canary": 0, "preview": 1, "alpha": 2, "beta": 3, "rc": 4, "": 5}

	// GitHub API 地址与 token（测试中会被临时替换，故为变量）
	apiBaseURL  = "https://api.github.com"
	githubToken = cmp.Or(os.Getenv("GITHUB_TOKEN"), os.Getenv("GH_TOKEN"))

	// HTTP 客户端
	transport = &http.Transport{
		// 显式保留环境变量代理（HTTPS_PROXY 等），自定义 Transport 默认不会读取
		Proxy:                 http.ProxyFromEnvironment,
		MaxIdleConns:          100,
		MaxIdleConnsPerHost:   20,
		IdleConnTimeout:       90 * time.Second,
		TLSHandshakeTimeout:   10 * time.Second,
		ExpectContinueTimeout: 1 * time.Second,
		ForceAttemptHTTP2:     true,
	}
	httpClient = &http.Client{
		Timeout:   15 * time.Second,
		Transport: transport,
	}
	// 下载资产计算 sha256 时文件可能较大，单独放宽超时时间并复用底层连接池
	downloadClient = &http.Client{
		Timeout:   5 * time.Minute,
		Transport: transport,
	}
)

// ===== 类型 =====
type (
	ghAsset struct {
		Name               string `json:"name"`
		Digest             string `json:"digest"`
		BrowserDownloadURL string `json:"browser_download_url"`
	}
	ghRelease struct {
		TagName   string    `json:"tag_name"`
		AssetsURL string    `json:"assets_url"`
		Assets    []ghAsset `json:"assets"`
	}
	caskMeta struct {
		Enabled    bool
		Repo       string
		ArmAsset   string
		IntelAsset string
	}
	caskFile struct {
		Content    string
		CurVersion string
		DualSha    bool
		URL        string
		Homepage   string
		ArchArm    string
		ArchIntel  string
		Meta       caskMeta
		Repo       string
	}
	verToken struct {
		isNum      bool
		num        int
		big        string // 超出 int 范围的数字段（已去前导 0），按十进制串比较
		prefix     string
		qualHasNum bool
		qualNum    int
		qualBig    string // 超出 int 范围的标识后缀数字（如 rc99999999999999999999）
		qualRest   string // 标识后缀数字之后的剩余部分（如 pre1-2 的 -2、rc10foo 的 foo）
	}
)

// ===== 程序入口 =====

func main() {
	var onlyFlag, caskFlag string
	flag.StringVar(&onlyFlag, "only", "", "只更新指定 cask，逗号分隔，支持 luvx-zap / luvx-zap.rb / zap（也可设环境变量 ONLY_CASKS）")
	flag.StringVar(&caskFlag, "cask", "", "同 -only，可与 -only 叠加")
	flag.Parse()

	// 环境变量/flag 可能来自工作流输入，仅空白时按未指定处理，避免误触发“指定参数为空”报错
	rawInputs := append([]string{strings.TrimSpace(onlyFlag), strings.TrimSpace(caskFlag), strings.TrimSpace(os.Getenv("ONLY_CASKS"))}, flag.Args()...)
	hasExplicitInput := strings.Join(rawInputs, "") != "" || len(flag.Args()) > 0
	selectors := collectSelectors(rawInputs...)
	if slices.ContainsFunc(selectors, func(s string) bool { return strings.HasPrefix(s, "-") }) {
		fatal("参数错误: 位置参数里出现以 - 开头的选项，flag 请写在前面（如 -only luvx-zap）")
	}
	if hasExplicitInput && len(selectors) == 0 {
		fatal("指定更新参数为空（未解析出有效 cask 名称），拒绝回退为全量更新")
	}
	isExplicit := len(selectors) > 0
	if githubToken == "" {
		fmt.Println("提示: 未设置 GITHUB_TOKEN 或 GH_TOKEN，使用未认证 GitHub API（限额 60 次/小时）；若触发限流请设置后重试")
	}

	root, err := findRepoRoot()
	must(err, "定位仓库根目录")
	files, err := filepath.Glob(filepath.Join(root, "Casks", "luvx-*.rb"))
	must(err, "扫描 Casks/luvx-*.rb")
	if len(files) == 0 {
		fatal("未找到 Casks/luvx-*.rb")
	}
	files, err = filterCaskFiles(files, selectors)
	must(err, "筛选指定 cask")

	fmt.Printf("开始处理 %d 个 luvx cask（指定模式=%v）\n", len(files), isExplicit)
	updated, failed, attempted := 0, 0, 0
	for _, rbPath := range files {
		rel, _ := filepath.Rel(root, rbPath)
		fmt.Println(strings.Repeat("-", 90))
		changed, tried, err := processCask(rbPath, rel, isExplicit)
		if tried {
			attempted++
		}
		switch {
		case err != nil:
			failed++
			fmt.Printf("[失败] %-28s %v\n", filepath.Base(rbPath), err)
		case changed:
			updated++
		}
	}
	fmt.Println(strings.Repeat("=", 90))
	fmt.Printf("完成: 已更新 %d 个，异常 %d 个，共处理 %d 个，跳过 %d 个\n", updated, failed, attempted, len(files)-attempted)
	// 指定模式：任一失败返回非零；全量模式：仅全部失败（疑似限流/断网）才返回非零，避免阻塞部分正常更新
	if failed > 0 && (isExplicit || (attempted > 0 && failed == attempted && updated == 0)) {
		fatal("存在处理失败的目标（或全量下全部失败）")
	}
}

func fatal(format string, a ...any) { fmt.Fprintf(os.Stderr, format+"\n", a...); os.Exit(1) }

func must(err error, what string) {
	if err != nil {
		fatal("%s失败: %v", what, err)
	}
}

// ===== 文件与参数筛选 =====

func findRepoRoot() (string, error) {
	cur, err := os.Getwd()
	if err != nil {
		return "", err
	}
	for {
		if st, err := os.Stat(filepath.Join(cur, "Casks")); err == nil && st.IsDir() {
			return cur, nil
		}
		parent := filepath.Dir(cur)
		if parent == cur {
			return "", fmt.Errorf("从当前目录向上未找到 Casks 目录")
		}
		cur = parent
	}
}

func collectSelectors(raws ...string) (out []string) {
	for _, raw := range raws {
		out = append(out, strings.FieldsFunc(raw, func(r rune) bool {
			// 同时兼容中文逗号/分号，方便手动触发时直接输入
			return strings.ContainsRune(",;，；", r) || unicode.IsSpace(r)
		})...)
	}
	return out
}

func normalizeSelectorName(raw string) string {
	s := strings.ReplaceAll(strings.TrimSpace(raw), `\`, "/")
	s = strings.TrimSuffix(s[strings.LastIndex(s, "/")+1:], ".rb")
	if s != "" && !strings.HasPrefix(s, "luvx-") {
		s = "luvx-" + s
	}
	return s
}

func filterCaskFiles(files, selectors []string) ([]string, error) {
	if len(selectors) == 0 {
		return files, nil
	}
	byName := make(map[string]string, len(files))
	for _, f := range files {
		name := strings.TrimSuffix(filepath.Base(f), ".rb")
		byName[name] = f
	}
	seen := make(map[string]bool)
	var selected []string
	for _, sel := range selectors {
		name := normalizeSelectorName(sel)
		f, ok := byName[name]
		if !ok {
			return nil, fmt.Errorf("未找到 %q 对应的 Casks/%s.rb（只支持 Casks/luvx-*.rb）", sel, name)
		}
		if !seen[name] {
			seen[name] = true
			selected = append(selected, f)
		}
	}
	return selected, nil
}

// ===== cask 解析与校验 =====

// processCask 返回 (是否更新, 是否尝试处理（未禁用）, 错误)；force 为显式指定模式时忽略 enabled=false
func processCask(rbPath, label string, force bool) (bool, bool, error) {
	data, err := os.ReadFile(rbPath)
	if err != nil {
		return false, true, fmt.Errorf("读取文件失败: %w", err)
	}
	shortName := strings.TrimSuffix(filepath.Base(rbPath), ".rb")
	info, err := parseCask(string(data), force)
	if err != nil {
		return false, true, err
	}
	if !info.Meta.Enabled {
		if !force {
			fmt.Printf("[跳过] %-28s auto-update 已禁用\n", shortName)
			return false, false, nil
		}
		fmt.Printf("[提示] %-28s 已显式指定更新，忽略 enabled=false\n", shortName)
	}

	release, err := fetchLatestRelease(info.Repo)
	if err != nil {
		return false, true, err
	}
	rawTag := strings.TrimSpace(release.TagName)
	if rawTag == "" {
		return false, true, fmt.Errorf("仓库 %s 最新 release 的 tag 为空", info.Repo)
	}
	tagName := normalizeVersion(rawTag)
	if tagName == "" {
		return false, true, fmt.Errorf("仓库 %s 最新 tag %q 不含数字，无法解析版本", info.Repo, rawTag)
	}
	// 与版本比较保持一致：日期型 tag（如 v2026-08-01-1）写入 cask 时也统一为点号分隔版本
	tagName = canonicalVersion(tagName)
	if !versionTagRe.MatchString(tagName) {
		return false, true, fmt.Errorf("仓库 %s 最新 tag %q 解析出的版本号 %q 含非法字符，拒绝更新", info.Repo, rawTag, tagName)
	}
	if compareVersions(canonicalVersion(info.CurVersion), tagName) >= 0 {
		fmt.Printf("[最新] %-28s 当前: %-12s 远端: %-12s (tag: %s)\n", shortName, info.CurVersion, tagName, rawTag)
		return false, true, nil
	}

	shaArm, shaIntel, err := resolveShas(info, tagName, rawTag, release.Assets)
	if err != nil && len(release.Assets) >= 30 && release.AssetsURL != "" {
		// /releases/latest 内嵌的 assets 只返回默认第一页（30 个）且不支持 per_page；
		// 达到页大小说明资产可能被截断，拉取完整分页列表后重试一次
		allAssets, aErr := listAllReleaseAssets(release.AssetsURL)
		if aErr != nil {
			return false, true, fmt.Errorf("远端版本 %s 资产匹配失败，拉取完整资产列表也失败: %v（原错误: %w）", tagName, aErr, err)
		}
		shaArm, shaIntel, err = resolveShas(info, tagName, rawTag, allAssets)
	}
	if err != nil {
		return false, true, fmt.Errorf("远端版本 %s 资产匹配失败（未修改文件）: %w", tagName, err)
	}
	newContent, err := replaceVersionAndSHA256(info.Content, tagName, shaArm, shaIntel)
	if err != nil {
		return false, true, fmt.Errorf("替换失败（未修改文件）: %w", err)
	}
	if err := writeFileAtomic(rbPath, []byte(newContent)); err != nil {
		return false, true, fmt.Errorf("写入文件失败: %w", err)
	}
	fmt.Printf("[更新] %-28s %s -> %s (%s)\n", shortName, info.CurVersion, tagName, label)
	return true, true, nil
}

func parseCask(content string, force bool) (caskFile, error) {
	info := caskFile{Content: content, DualSha: dualRe.MatchString(content), Meta: parseMeta(content)}
	if !info.Meta.Enabled && !force {
		return info, nil // 禁用且未显式指定时跳过格式校验
	}
	info.CurVersion = submatch(versionRe, content, 1)
	info.URL = firstSubmatch(urlRe, content)
	info.Homepage = firstSubmatch(homepageRe, content)
	info.ArchArm = submatch(archRe, content, 1)
	info.ArchIntel = submatch(archRe, content, 2)
	info.Repo = cmp.Or(info.Meta.Repo, extractRepo(info.URL), extractRepo(info.Homepage))

	if info.CurVersion == "" {
		return info, fmt.Errorf("未找到 version 字段")
	}
	if onArchRe.MatchString(content) {
		return info, fmt.Errorf("不支持 on_arm/on_intel 分块写法，请改用 arch + 单行 url 或 # auto-update 注释")
	}
	if err := checkShaStanza(content); err != nil {
		return info, err
	}
	if info.URL == "" {
		return info, fmt.Errorf("未找到主下载 url 字段")
	}
	if info.Repo == "" {
		return info, fmt.Errorf("无法从 url 或 homepage 提取 GitHub owner/repo，请用 # auto-update: repo=owner/repo 指定")
	}
	if !isValidRepo(info.Repo) {
		return info, fmt.Errorf("GitHub repo %q 格式非法（应为 owner/repo），请检查 # auto-update: repo=... 或 url", info.Repo)
	}
	return info, nil
}

func parseMeta(content string) caskMeta {
	meta := caskMeta{Enabled: true}
	for _, m := range metaRe.FindAllStringSubmatch(content, -1) {
		// 兼容 `repo = owner/repo` 这类等号两侧带空格的写法
		tokens := strings.FieldsFunc(metaEqSpaceRe.ReplaceAllString(m[1], "="), func(r rune) bool {
			return unicode.IsSpace(r) || r == ',' || r == ';'
		})
		for _, tok := range tokens {
			k, v, hasEq := strings.Cut(tok, "=")
			if !hasEq {
				if isOff(tok) {
					meta.Enabled = false
				} else if t := strings.ToLower(tok); t == "true" || t == "on" || t == "enable" || t == "enabled" {
					meta.Enabled = true
				}
				continue
			}
			switch strings.ToLower(strings.TrimSpace(k)) {
			case "enabled", "enable", "auto":
				meta.Enabled = !isOff(v)
			case "repo":
				meta.Repo = normalizeRepo(v)
			case "arm", "arm64", "apple":
				meta.ArmAsset = v
			case "intel", "amd64", "x64":
				meta.IntelAsset = v
			}
		}
	}
	return meta
}

func isOff(v string) bool {
	switch strings.ToLower(strings.TrimSpace(v)) {
	case "false", "0", "off", "no", "disable", "disabled":
		return true
	}
	return false
}

// checkShaStanza 校验 sha256 定义：恰好 1 行 sha256，格式为单行或 arm/intel 双行，
// 不含额外平台条目（如 arm64_linux/x86_64_linux），且定义内的哈希数量与格式一致
func checkShaStanza(content string) error {
	switch n := len(shaLineRe.FindAllStringIndex(content, -1)); {
	case n == 0:
		return fmt.Errorf("未找到 sha256 字段")
	case n > 1:
		return fmt.Errorf("检测到 %d 行 sha256，仅支持单行或 arm/intel 组合格式", n)
	}
	if loc := dualRe.FindStringIndex(content); loc != nil {
		if len(shaHashRe.FindAllString(content[loc[0]:loc[1]], -1)) != 2 || hasExtraShaEntry(content, loc[1]) {
			return fmt.Errorf("sha256 数量与格式不匹配（仅支持单行或 arm/intel 双行）")
		}
		return nil
	}
	loc := singleRe.FindStringIndex(content)
	if loc == nil {
		return fmt.Errorf("未找到 sha256 字段（仅支持单行 sha256 \"...\" 或 arm/intel 双行）")
	}
	if len(shaHashRe.FindAllString(content[loc[0]:loc[1]], -1)) != 1 || hasExtraShaEntry(content, loc[1]) {
		return fmt.Errorf("sha256 数量与格式不匹配（仅支持单行或 arm/intel 双行）")
	}
	return nil
}

// hasExtraShaEntry 检查 sha 定义匹配结束位置之后（同行剩余部分与后续续行）是否还有额外的 key: "..." 条目
// 允许中间隔着空行/注释行，避免注释把额外的平台条目藏过去
func hasExtraShaEntry(text string, end int) bool {
	rest := text[end:]
	// 同行剩余部分
	line := rest
	if i := strings.IndexByte(rest, '\n'); i >= 0 {
		line, rest = rest[:i], rest[i+1:]
	} else {
		rest = ""
	}
	if shaExtraRe.MatchString(stripRubyComment(line)) {
		return true
	}
	// 后续行：跳过空行与纯注释行，遇到第一行有效代码即结束判断
	for rest != "" {
		line = rest
		if i := strings.IndexByte(rest, '\n'); i >= 0 {
			line, rest = rest[:i], rest[i+1:]
		} else {
			rest = ""
		}
		code := strings.TrimSpace(stripRubyComment(line))
		if code == "" {
			continue
		}
		return shaExtraRe.MatchString(code)
	}
	return false
}

// stripRubyComment 去掉行尾 Ruby 注释（# 位于行首或空白后且不是 #{...} 插值）
func stripRubyComment(s string) string {
	for i := 0; i < len(s); i++ {
		if s[i] != '#' || (i+1 < len(s) && s[i+1] == '{') {
			continue
		}
		if i == 0 || s[i-1] == ' ' || s[i-1] == '\t' {
			return s[:i]
		}
	}
	return s
}

func submatch(re *regexp.Regexp, s string, idx int) string {
	if m := re.FindStringSubmatch(s); len(m) > idx {
		return m[idx]
	}
	return ""
}

// firstSubmatch 返回首个非空捕获组，用于同一字段存在双引号/单引号两种匹配分支的写法
func firstSubmatch(re *regexp.Regexp, s string) string {
	m := re.FindStringSubmatch(s)
	if len(m) < 2 {
		return ""
	}
	for _, v := range m[1:] {
		if v != "" {
			return v
		}
	}
	return ""
}

// ===== 仓库地址解析 =====

func isValidRepo(repo string) bool {
	if !validRepoRe.MatchString(repo) {
		return false
	}
	name := strings.SplitN(repo, "/", 2)[1]
	return strings.Trim(name, ".") != "" && !strings.HasSuffix(name, ".")
}

func normalizeRepo(raw string) string {
	if r := extractRepo(raw); r != "" {
		return r
	}
	s := strings.TrimSpace(raw)
	// 兼容 git@github.com:owner/repo.git / ssh://git@github.com/owner/repo 等 SSH 写法
	for _, prefix := range []string{"git@github.com:", "ssh://git@github.com/", "github.com:"} {
		if rest, ok := strings.CutPrefix(s, prefix); ok {
			s = rest
			break
		}
	}
	s = strings.Trim(s, "/")
	s = strings.TrimSuffix(s, ".git")
	return strings.Trim(s, "/")
}

func extractRepo(raw string) string {
	if m := ghRepoRe.FindStringSubmatch(raw); len(m) >= 3 {
		return m[1] + "/" + strings.TrimSuffix(m[2], ".git")
	}
	return ""
}

// ===== GitHub API 与资产 sha256 =====

// sameOrigin 判断两个 URL 的 scheme 与 host 是否一致
func sameOrigin(a, b string) bool {
	ua, errA := url.Parse(a)
	ub, errB := url.Parse(b)
	return errA == nil && errB == nil &&
		strings.EqualFold(ua.Scheme, ub.Scheme) && strings.EqualFold(ua.Host, ub.Host)
}

func newAPIRequest(rawURL string) (*http.Request, error) {
	req, err := http.NewRequest(http.MethodGet, rawURL, nil)
	if err != nil {
		return nil, err
	}
	req.Header.Set("Accept", "application/vnd.github+json")
	// 仅向当前 GitHub API 同源地址发送 token，避免响应里的 URL 把凭证带到第三方主机
	if githubToken != "" && sameOrigin(rawURL, apiBaseURL) {
		req.Header.Set("Authorization", "Bearer "+githubToken)
	}
	return req, nil
}

func checkAPIResponse(resp *http.Response) error {
	if resp.StatusCode/100 == 2 {
		return nil
	}
	hint := ""
	if resp.Header.Get("X-RateLimit-Remaining") == "0" {
		hint = "；API 速率限制已耗尽（X-RateLimit-Remaining=0），请设置 GITHUB_TOKEN 或 GH_TOKEN 环境变量提升额度"
	}
	return fmt.Errorf("请求 GitHub API 失败: HTTP %s（可能触发限流或仓库无正式 Release）%s", resp.Status, hint)
}

func fetchLatestRelease(repo string) (*ghRelease, error) {
	req, err := newAPIRequest(apiBaseURL + "/repos/" + repo + "/releases/latest")
	if err != nil {
		return nil, err
	}
	resp, err := httpClient.Do(req)
	if err != nil {
		return nil, fmt.Errorf("请求 GitHub API 失败: %w", err)
	}
	defer resp.Body.Close()
	if err := checkAPIResponse(resp); err != nil {
		return nil, err
	}
	var release ghRelease
	if err := json.UnmarshalRead(resp.Body, &release); err != nil {
		return nil, fmt.Errorf("解析响应失败: %w", err)
	}
	return &release, nil
}

// listAllReleaseAssets 分页拉取某个 release 的全部资产（List release assets 支持 per_page 最大 100）
func listAllReleaseAssets(assetsURL string) ([]ghAsset, error) {
	if !sameOrigin(assetsURL, apiBaseURL) {
		return nil, fmt.Errorf("资产分页地址与 GitHub API 不同源或无效，拒绝请求: %s", assetsURL)
	}
	u, err := url.Parse(assetsURL)
	if err != nil {
		return nil, err
	}
	q := u.Query()
	q.Set("per_page", "100")

	const perPage = 100
	const maxPages = 20 // 上限保护：最多 2000 个资产，避免异常响应导致死循环
	var all []ghAsset
	for page := 1; page <= maxPages; page++ {
		q.Set("page", strconv.Itoa(page))
		u.RawQuery = q.Encode()
		req, err := newAPIRequest(u.String())
		if err != nil {
			return nil, err
		}
		resp, err := httpClient.Do(req)
		if err != nil {
			return nil, fmt.Errorf("请求资产分页失败 (page=%d): %w", page, err)
		}
		if err := checkAPIResponse(resp); err != nil {
			resp.Body.Close()
			return nil, fmt.Errorf("资产分页 page=%d: %w", page, err)
		}
		var pageAssets []ghAsset
		decErr := json.UnmarshalRead(resp.Body, &pageAssets)
		resp.Body.Close()
		if decErr != nil {
			return nil, fmt.Errorf("解析资产分页失败 (page=%d): %w", page, decErr)
		}
		all = append(all, pageAssets...)
		if len(pageAssets) < perPage {
			return all, nil
		}
	}
	return nil, fmt.Errorf("资产分页超过上限（%d 页），列表可能被截断", maxPages)
}

func resolveShas(info caskFile, tagName, rawTag string, assets []ghAsset) (string, string, error) {
	byURL, byName := make(map[string]*ghAsset, len(assets)), make(map[string]*ghAsset, len(assets))
	for i := range assets {
		a := &assets[i]
		if a.BrowserDownloadURL != "" {
			byURL[normalizeDownloadURL(a.BrowserDownloadURL)] = a
		}
		if a.Name != "" {
			byName[a.Name] = a
		}
	}

	// sha 缓存：同一资产被多模板/多轮版本匹配时不重复下载计算
	shaCache := make(map[*ghAsset]string, len(assets))
	getSHA := func(a *ghAsset) (string, error) {
		if s, ok := shaCache[a]; ok {
			return s, nil
		}
		s, err := assetSHA256(a)
		if err == nil {
			shaCache[a] = s
		}
		return s, err
	}

	// 未指定 intel 模板时：无 arm 模板或双 sha 场景回退用 rb 的 url；arm 模板含 #{arch} 则复用，否则沿用 arm
	armTpl := cmp.Or(info.Meta.ArmAsset, info.URL)
	intelTpl := info.Meta.IntelAsset
	if intelTpl == "" {
		if info.Meta.ArmAsset == "" || (!strings.Contains(info.Meta.ArmAsset, "#{arch}") && (info.DualSha || info.ArchArm != "" && info.ArchIntel != "")) {
			intelTpl = info.URL
		} else {
			intelTpl = info.Meta.ArmAsset
		}
	}

	vers := []string{tagName}
	if rawTag != tagName {
		vers = append(vers, rawTag)
	}
	var lastArmRef, lastIntelRef string
	var lastErr error
	for _, ver := range vers {
		armR := renderTemplate(armTpl, ver, info.ArchArm)
		intelR := renderTemplate(intelTpl, ver, info.ArchIntel)
		lastArmRef, lastIntelRef = normalizeDownloadURL(armR), normalizeDownloadURL(intelR)

		armA := lookupAsset(armR, byURL, byName)
		intelA := armA
		if armR != intelR || lastArmRef != lastIntelRef {
			intelA = lookupAsset(intelR, byURL, byName)
		}
		if armA == nil || (info.DualSha && intelA == nil) {
			continue
		}
		shaArm, err := getSHA(armA)
		if err != nil {
			lastErr = fmt.Errorf("arm 资产 %s: %w", armA.Name, err)
			continue
		}
		if !info.DualSha {
			return shaArm, "", nil
		}
		shaIntel, err := getSHA(intelA)
		if err != nil {
			lastErr = fmt.Errorf("intel 资产 %s: %w", intelA.Name, err)
			continue
		}
		return shaArm, shaIntel, nil
	}

	if strings.Contains(armTpl, "#{arch}") && info.ArchArm == "" {
		return "", "", fmt.Errorf("模板含 #{arch} 但 rb 缺少 arm 的 arch 值，请补充 arch 或用 # auto-update: arm=... intel=... 指定")
	}
	if info.DualSha && strings.Contains(intelTpl, "#{arch}") && info.ArchIntel == "" {
		return "", "", fmt.Errorf("模板含 #{arch} 但 rb 缺少 intel 的 arch 值，请补充 arch 或用 # auto-update: arm=... intel=... 指定")
	}
	if lastErr != nil {
		return "", "", fmt.Errorf("获取 sha256 失败（arm=%q intel=%q）: %w", lastArmRef, lastIntelRef, lastErr)
	}
	return "", "", fmt.Errorf("未找到匹配资产: arm=%q intel=%q", lastArmRef, lastIntelRef)
}

// assetSHA256 优先读取 GitHub API 返回的资产 digest；老资产缺少 digest 时兜底流式下载计算 sha256（不落盘）
func assetSHA256(a *ghAsset) (string, error) {
	if s := parseSha256Digest(a.Digest); s != "" {
		return s, nil
	}
	if a.BrowserDownloadURL == "" {
		return "", fmt.Errorf("资产缺少 digest 且无下载地址")
	}
	fmt.Printf("[提示] 资产 %s 缺少 digest，流式下载计算 sha256\n", a.Name)
	req, err := http.NewRequest(http.MethodGet, a.BrowserDownloadURL, nil)
	if err != nil {
		return "", err
	}
	// 禁止 Go 自动解压 gzip（否则算出的是解压后哈希，与 Homebrew/curl 落盘原始字节不一致）；
	// 仅向 GitHub 域名通过 HTTPS 附带 token，避免下载地址指向第三方主机时泄露凭证
	req.Header.Set("Accept-Encoding", "identity")
	host := strings.ToLower(req.URL.Hostname())
	if githubToken != "" && req.URL.Scheme == "https" && (host == "github.com" || strings.HasSuffix(host, ".github.com")) {
		req.Header.Set("Authorization", "Bearer "+githubToken)
	}
	resp, err := downloadClient.Do(req)
	if err != nil {
		return "", fmt.Errorf("下载资产失败: %w", err)
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("下载资产失败: HTTP %s", resp.Status)
	}
	ct := strings.ToLower(resp.Header.Get("Content-Type"))
	if strings.HasPrefix(ct, "text/html") || strings.HasPrefix(ct, "application/xhtml") {
		return "", fmt.Errorf("下载资产返回 HTML 内容（Content-Type: %s），疑似错误页，拒绝计算 sha256", ct)
	}
	h := sha256.New()
	if _, err := io.Copy(h, resp.Body); err != nil {
		return "", fmt.Errorf("计算 sha256 失败: %w", err)
	}
	return hex.EncodeToString(h.Sum(nil)), nil
}

func isSha256(s string) bool {
	b, err := hex.DecodeString(s)
	return err == nil && len(b) == 32
}

func parseSha256Digest(digest string) string {
	s := strings.TrimSpace(digest)
	if len(s) >= 7 && strings.EqualFold(s[:7], "sha256:") {
		s = strings.TrimSpace(s[7:])
	}
	s = strings.ToLower(s)
	if !isSha256(s) {
		return ""
	}
	return s
}

func renderTemplate(tpl, version, archVal string) string {
	return strings.ReplaceAll(strings.ReplaceAll(tpl, "#{version}", version), "#{arch}", archVal)
}

func lookupAsset(rendered string, byURL, byName map[string]*ghAsset) *ghAsset {
	if a := byURL[normalizeDownloadURL(rendered)]; a != nil {
		return a
	}
	pathPart, _, _ := strings.Cut(rendered, "?") // 先去掉查询串再取 basename，避免查询串里的 / 干扰
	base := pathPart[strings.LastIndex(pathPart, "/")+1:]
	if decoded, err := url.PathUnescape(base); err == nil {
		base = decoded
	}
	return byName[base]
}

func normalizeDownloadURL(raw string) string {
	if i := strings.Index(raw, "https://github.com/"); i >= 0 {
		return raw[i:]
	}
	return raw
}

// ===== 文件写入与 version/sha 替换 =====

func replaceVersionAndSHA256(text, newVer, shaArm, shaIntel string) (string, error) {
	shaArm, shaIntel = strings.ToLower(strings.TrimSpace(shaArm)), strings.ToLower(strings.TrimSpace(shaIntel))
	if newVer == "" || !isSha256(shaArm) {
		return "", fmt.Errorf("新版本号为空或 arm sha256 非法，拒绝写入")
	}
	if !versionTagRe.MatchString(newVer) {
		return "", fmt.Errorf("版本号 %q 含非法字符（仅允许字母、数字和 . _ + -），拒绝写入", newVer)
	}
	if !versionRe.MatchString(text) {
		return "", fmt.Errorf("未找到 version 行")
	}
	if err := checkShaStanza(text); err != nil {
		return "", fmt.Errorf("%v，拒绝写入", err)
	}
	dual := dualRe.MatchString(text)
	if dual && !isSha256(shaIntel) {
		return "", fmt.Errorf("双平台 sha256 格式缺少合法 intel sha256，拒绝写入")
	}
	text = replaceFirst(versionRe, text, func(m string) string {
		return fmt.Sprintf(`%sversion "%s"`, indentOf(m), newVer)
	})

	switch {
	case dual:
		text = replaceFirst(dualRe, text, func(m string) string {
			ind := indentOf(m)
			if !strings.Contains(m, "\n") {
				return fmt.Sprintf(`%ssha256 arm: "%s", intel: "%s"`, ind, shaArm, shaIntel)
			}
			eol, intInd := "\n", ""
			if strings.Contains(m, "\r\n") {
				eol = "\r\n"
			}
			if i := strings.Index(m, "\n"); i >= 0 {
				intInd = indentOf(m[i+1:])
			}
			return fmt.Sprintf("%ssha256 arm:   \"%s\",%s%sintel: \"%s\"", ind, shaArm, eol, intInd, shaIntel)
		})
	case singleRe.MatchString(text):
		text = replaceFirst(singleRe, text, func(m string) string {
			return fmt.Sprintf(`%ssha256 "%s"`, indentOf(m), shaArm)
		})
	default:
		return "", fmt.Errorf("未找到匹配的 sha256 格式")
	}
	return text, nil
}

// replaceFirst 替换 text 中首个匹配片段
func replaceFirst(re *regexp.Regexp, text string, build func(string) string) string {
	loc := re.FindStringIndex(text)
	if loc == nil {
		return text
	}
	return text[:loc[0]] + build(text[loc[0]:loc[1]]) + text[loc[1]:]
}

func indentOf(s string) string { return s[:len(s)-len(strings.TrimLeft(s, " \t"))] }

// writeFileAtomic 写同目录临时文件后原子 rename，保留原文件权限
func writeFileAtomic(path string, data []byte) error {
	st, err := os.Stat(path)
	if err != nil {
		return err
	}
	tmp, err := os.CreateTemp(filepath.Dir(path), filepath.Base(path)+".tmp-*")
	if err != nil {
		return err
	}
	tmpName := tmp.Name()
	defer os.Remove(tmpName)
	if _, err := tmp.Write(data); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Chmod(st.Mode().Perm()); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Close(); err != nil {
		return err
	}
	return os.Rename(tmpName, path)
}

// ===== 版本号解析与比较 =====

// normalizeVersion 去掉 tag 非数字前缀（v1.2.3、macos-v0.10.4 → 1.2.3、0.10.4）
func normalizeVersion(tag string) string {
	return tagPrefixRe.ReplaceAllString(strings.TrimSpace(tag), "")
}

func canonicalVersion(v string) string {
	out := cmp.Or(normalizeVersion(v), strings.TrimSpace(v))
	if dateVersionRe.MatchString(out) {
		return strings.ReplaceAll(out, "-", ".")
	}
	// 日期版本带预发布后缀：只把前面日期部分的 - 归一化为 .，
	// 保留后缀的 - 作为预发布分隔符（否则 2026-07-10-rc1 会被当成主版本 2026 而误判为更旧）
	if m := datePreRe.FindStringSubmatch(out); len(m) == 3 {
		out = strings.ReplaceAll(m[1], "-", ".") + "-" + m[2]
	}
	return out
}

func parseVerToken(s string) verToken {
	if s == "" {
		return verToken{isNum: true}
	}
	// 数字开头：纯数字，或数字带后缀（3a、0rc1 等）
	i := 0
	for i < len(s) && s[i] >= '0' && s[i] <= '9' {
		i++
	}
	if i == 0 {
		return parseQualToken(s)
	}
	t := verToken{isNum: true}
	if n, err := strconv.Atoi(s[:i]); err == nil {
		t.num = n
	} else if big := strings.TrimLeft(s[:i], "0"); big != "" {
		t.big = big
	}
	if i < len(s) {
		q := parseQualToken(s[i:])
		t.prefix, t.qualHasNum, t.qualNum, t.qualBig, t.qualRest = q.prefix, q.qualHasNum, q.qualNum, q.qualBig, q.qualRest
	}
	return t
}

// cmpNumStr 比较两个数字段：常规走 int，超出 int 范围时按十进制位数/字典序比较
func cmpNumStr(aNum int, aBig string, bNum int, bBig string) int {
	if aBig == "" && bBig == "" {
		return cmp.Compare(aNum, bNum)
	}
	sa, sb := aBig, bBig
	if sa == "" {
		sa = strconv.Itoa(aNum)
	}
	if sb == "" {
		sb = strconv.Itoa(bNum)
	}
	return cmp.Or(cmp.Compare(len(sa), len(sb)), strings.Compare(sa, sb))
}

func cmpNum(a, b verToken) int { return cmpNumStr(a.num, a.big, b.num, b.big) }

// parseQualToken 解析非纯数字标识（rc1、beta.2 的一段、a、pre1-2 的一段等）为 前缀 + 可选数字 + 剩余部分
func parseQualToken(s string) verToken {
	i := 0
	for i < len(s) && (s[i] < '0' || s[i] > '9') {
		i++
	}
	t := verToken{prefix: strings.ToLower(strings.TrimRight(s[:i], "-_."))}
	if i < len(s) {
		j := i
		for j < len(s) && s[j] >= '0' && s[j] <= '9' {
			j++
		}
		t.qualHasNum = true
		digits := s[i:j]
		if n, err := strconv.Atoi(digits); err == nil {
			t.qualNum = n
		} else {
			t.qualBig = strings.TrimLeft(digits, "0")
		}
		t.qualRest = s[j:]
	}
	return t
}

func qualRankOf(p string) int {
	if r, ok := qualRank[p]; ok {
		return r
	}
	return qualRank["dev"]
}

func cmpQual(a, b verToken) int {
	return cmp.Or(
		cmp.Compare(qualRankOf(a.prefix), qualRankOf(b.prefix)),
		strings.Compare(a.prefix, b.prefix),
		cmpQualDetail(a, b),
	)
}

func cmpQualDetail(a, b verToken) int {
	if a.qualHasNum != b.qualHasNum {
		// 带数字后缀 > 纯标识（如 rc1 > rc、alpha0 > alpha）
		if a.qualHasNum {
			return 1
		}
		return -1
	}
	return cmp.Or(
		cmpNumStr(a.qualNum, a.qualBig, b.qualNum, b.qualBig),
		cmpMixed(a.qualRest, b.qualRest),
	)
}

// cmpMixed 交替按数字段（数值比较）和非数字段（字典序）比较剩余后缀，避免 -2、foo1 等混合片段丢失顺序
func cmpMixed(a, b string) int {
	i, j := 0, 0
	for i < len(a) && j < len(b) {
		da := a[i] >= '0' && a[i] <= '9'
		db := b[j] >= '0' && b[j] <= '9'
		if da != db {
			return strings.Compare(a[i:], b[j:])
		}
		si, sj := i, j
		for i < len(a) && (a[i] >= '0' && a[i] <= '9') == da {
			i++
		}
		for j < len(b) && (b[j] >= '0' && b[j] <= '9') == db {
			j++
		}
		sa, sb := a[si:i], b[sj:j]
		if da {
			na, errA := strconv.Atoi(sa)
			nb, errB := strconv.Atoi(sb)
			ba, bb := "", ""
			if errA != nil {
				ba = strings.TrimLeft(sa, "0")
			}
			if errB != nil {
				bb = strings.TrimLeft(sb, "0")
			}
			if c := cmpNumStr(na, ba, nb, bb); c != 0 {
				return c
			}
		} else if c := strings.Compare(sa, sb); c != 0 {
			return c
		}
	}
	// 剩余更多片段的一侧更大（如 -2-1 > -2）
	return cmp.Compare(len(a)-i, len(b)-j)
}

// suffixPrefixRank 为数字段后的后缀提供严格递增的优先级，保证 cmpSuffix 具有传递性：
// 已知预发布（dev=0 ... rc=4） < 正式版无后缀（5） < 未知字母修订后缀（6，如 1.2.3a > 1.2.3）
// 注意不能直接混用 cmpQual 的 qualRankOf（未知标识在 qualRankOf 中排 dev 级），否则会形成 a < b < c 但 a > c 的循环
func suffixPrefixRank(p string) int {
	if p == "" {
		return qualRank[""]
	}
	if r, ok := qualRank[p]; ok {
		return r
	}
	return qualRank[""] + 1
}

// cmpSuffix 比较同号数字的后缀：已知预发布标识小于正式版（1.0rc1 < 1.0），未知字母后缀视为修订（1.2.3a > 1.2.3）
func cmpSuffix(a, b verToken) int {
	return cmp.Or(
		cmp.Compare(suffixPrefixRank(a.prefix), suffixPrefixRank(b.prefix)),
		strings.Compare(a.prefix, b.prefix),
		cmpQualDetail(a, b),
	)
}

func cmpTok(a, b verToken, pre bool) int {
	if a.isNum && b.isNum {
		if c := cmpNum(a, b); c != 0 {
			return c
		}
		return cmpSuffix(a, b)
	}
	if a.isNum != b.isNum { // 主版本里数字 > 标识；预发布里数字 < 标识
		if a.isNum == pre {
			return -1
		}
		return 1
	}
	return cmpQual(a, b)
}

func splitVersion(v string) (core, pre []verToken, hasPre bool) {
	// 先剥离 +build 元数据再做日期版本归一化，否则 2026-07-10+1 不会匹配日期格式，
	// 其中的 -07-10 会被误当作预发布后缀
	v, _, _ = strings.Cut(v, "+")
	v = canonicalVersion(v)
	coreStr, preStr, hasPre := strings.Cut(v, "-")
	for _, p := range strings.Split(coreStr, ".") {
		core = append(core, parseVerToken(p))
	}
	if hasPre {
		for _, p := range strings.Split(preStr, ".") {
			pre = append(pre, parseVerToken(p))
		}
	}
	return
}

// compareVersions 返回 -1/0/1：支持多段数字、预发布（-rc1/-beta.2）、点分标识、v/macos-v 前缀与日期版本
func compareVersions(a, b string) int {
	ac, ap, aHasPre := splitVersion(a)
	bc, bp, bHasPre := splitVersion(b)
	for i := 0; i < max(len(ac), len(bc)); i++ {
		at, bt := verToken{isNum: true}, verToken{isNum: true}
		if i < len(ac) {
			at = ac[i]
		}
		if i < len(bc) {
			bt = bc[i]
		}
		if c := cmpTok(at, bt, false); c != 0 {
			return c
		}
	}
	if aHasPre != bHasPre { // 正式版 > 同号预发布版
		if aHasPre {
			return -1
		}
		return 1
	}
	for i := 0; i < max(len(ap), len(bp)); i++ {
		if i >= len(ap) {
			return -1
		}
		if i >= len(bp) {
			return 1
		}
		if c := cmpTok(ap[i], bp[i], true); c != 0 {
			return c
		}
	}
	return 0
}
