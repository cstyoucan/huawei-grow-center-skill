# huawei-grow-center-skill

自动完成华为云开发者成长中心（[grow.developer.huaweicloud.com](https://grow.developer.huaweicloud.com/)）的每日任务并领取积分。

在 [shiyu0806/huawei-grow-center-skill](https://github.com/shiyu0806/huawei-grow-center-skill) 的基础上，补齐了 2026-12 站点改版后的实际做法，并附带一个可直接复用的浏览器启动器。

## 这个 skill 解决什么问题

华为云成长中心的任务清单会不定期调整，且很多任务的**计分触发点并不等于页面上的按钮**——比如 Star 了仓库但没做账号绑定就不计分，DevSpace 复用了旧容器也不计分。这个 skill 把每条任务的真实判定条件、以及踩过的坑记录下来，让 agent 能一次性做对。

## 内容

| 文件 | 说明 |
|---|---|
| `SKILL.md` | 完整做法：任务清单、每项的计分触发点、CSRF 与接口现状、登录态处理、失败排查 |
| `scripts/hw-browser.sh` | 浏览器启动器：驱动本机 Chrome，自动继承出口代理、端口探活与回退、加 `--no-sandbox` |
| `skill.yaml` | skill 元信息 |

## 安装

```bash
git clone https://github.com/<your-name>/huawei-grow-center-skill.git \
  ~/.workbuddy/skills/huawei-grow-center
chmod +x ~/.workbuddy/skills/huawei-grow-center/scripts/hw-browser.sh
```

放到你所使用 agent 的 skill 目录即可，`SKILL.md` 的 frontmatter 已包含 `name` 与 `description`。

## 使用

1. 让 agent 读 `SKILL.md`，先看成长中心当天的任务列表，再按周期逐项执行。
2. 首次使用需要**用户本人在执行用浏览器窗口里登录**华为云；GitCode/AtomGit 需要另做一次登录（两套账号体系不共享）。
3. 每完成一项去「积分明细」账本核对，不要只看页面顶部总分——那里会滞后。

启动器常用命令：

```bash
scripts/hw-browser.sh open https://grow.developer.huaweicloud.com/
scripts/hw-browser.sh snapshot
scripts/hw-browser.sh click <ref>
scripts/hw-browser.sh eval '() => document.title'
scripts/hw-browser.sh close-all
```

## 主要发现（2026-12 实测）

- **签到不一定自动完成**，任务卡片是 `0/1` 时需要手动点「签到」。
- **Star 鸿蒙案例仓必须先做 GitCode/AtomGit 绑定**，直接在 gitcode.com 上 Star 完全不计分；绑定后平台会回溯识别已 Star 的仓库。
- **DevSpace 只认「新建体验版容器」这条链路**，复用旧容器不计分；要先用「释放」销毁再重进。
- **每日 Star 要求换仓**，案例详情页底部的「案例公仓」就是该案例对应的仓库地址。
- 旧的签到接口已失效（返回 `HD.67520095`），任务清单接口的 `category_key` 也只剩一个可用且返回空——**任务状态以页面 DOM 为准**。
- 新版 CSRF 直接读 cookie `csrf-eco`，作为请求头 `csrf`。

## 注意

- 全程不下单、不付费、不创建付费云资源；DevSpace 只用免费的「体验版」，用完释放。
- 登录态是 session cookie，浏览器关闭即失效；定时任务遇到登录页会停下等用户手动登录，不会代填凭据。
- 本项目与华为云官方无关，接口和页面随时可能变化，以实际页面为准。

## 使用条款

本仓库为只读发布，仅用于阅读与自行取用：

- 任何人可以自由查看、clone、按 MIT 协议使用；
- 不接受 PR，也没有写权限（GitHub 公共仓库默认只有所有者可推送，本仓库已关闭 Issues 与 Wiki）；
- 如需改动，请自行 Fork 后维护自己的版本。

## License

MIT，见 [LICENSE](LICENSE)。原始版本版权归 [shiyu0806](https://github.com/shiyu0806) 所有。
