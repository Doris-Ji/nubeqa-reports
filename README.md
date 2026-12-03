# Fixed-path HTML 报表宿主（GitHub Pages 版）

固定地址形态对齐公司文档站：

```text
https://docs.int.bayer.com/nubeqa/
↓ 公共 GitHub 等价地址
https://doris-ji.github.io/nubeqa-reports/
```

路径里的 `nubeqa` 来自 `site.json` 的 `slug`（仅作为标题/标识；GitHub Pages 的固定路径由仓库名决定）。
新 HTML 发布到 `generated/` 并 push 后，打开固定地址即始终看到最新报表（index.html 自动跳转到最新一份）。

## 一次性设置

```powershell
# 1. 克隆本仓库后，在 GitHub 仓库页面启用 Pages：
#    Settings → Pages → Source: Deploy from a branch → Branch: main / (root) → Save
#    约 1 分钟后，固定地址生效：https://doris-ji.github.io/nubeqa-reports/
```

## 更新报表

- 直接把 `.html` 放到 `generated/`，然后运行一次 `.\publish.ps1 <该文件>` 刷新 index.html 并 push
- 或一步到位（复制 + 刷新 + push）：

```powershell
.\publish.ps1 .\templates\sample-report.html -Name weekly
```

加 `-NoPush` 可只在本地发布、不推送。

## 配置 `site.json`

```json
{
  "slug": "nubeqa",
  "title": "NUBEQA Reports"
}
```

## 与真实 docs.int.bayer.com 的关系

本项目在公共 GitHub Pages 上复刻 **同样的固定路径 URL 形态**。真正发布到 `https://docs.int.bayer.com/<slug>/` 需要公司文档平台的发布权限与流程（内部 GitHub 仓库 + CI）。两者目录结构一致，将来要迁回内网时，`generated/` 的内容可以直接复用。

## 目录

| 路径 | 作用 |
| --- | --- |
| `site.json` | 站点 slug / 标题 |
| `index.html` | 固定地址入口，自动跳转到最新报表 |
| `generated/` | 报表输出目录（固定 URL 读这里） |
| `templates/` | 示例模板 |
| `publish.ps1` | 发布到 `generated/`、刷新 index.html 并 git push |
