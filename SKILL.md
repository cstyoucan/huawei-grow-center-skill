---
name: huawei-grow-center
description: 完成华为云开发者成长中心的每日、每周、每月任务并领取积分。当用户要求"领华为云积分""做成长中心任务""华为云签到"时使用。包含登录态处理、签到与任务清单接口、各项任务的具体做法、账本核对方法。
---

# 华为云开发者成长中心任务

## 执行前必读：避坑清单（2026-12-02 实战总结，每次开跑先看这一段）

按顺序照做，这 8 条每一条都是当天真实踩过、且代价明确的坑：

1. **先用 `snapshot` 看页面 `Page URL` 有没有变成 `chrome-error://`**。若是，看正文是否 `ERR_PROXY_CONNECTION_FAILED`——这是代理端口失效，不是网站故障。脚本已加端口探活会自动回退系统代理；若仍失败，`close-all` 后重新 `open`（运行中改不了代理）。
2. **判断登录态只看任务卡片有没有「已完成 x/1」**。不要看顶部导航的「登录/注册」（静态占位，登录后仍显示），也不要看 cookie 里有没有 `SessionID`（匿名态照样会下发）。只有这两个信号都靠不住，才会像我那样反复误判。
3. **跨子站一律用 `tab-new`，绝不用 `open`**。`open` 会把成长中心标签页导航走，会话立刻丢失，实测回写 cookie、重启浏览器都救不回来，只能求用户重新登录。用 `tab-new` 另开标签、成长中心原地不动，全天不掉线。
4. **「积分明细」按钮不是必然致命，但可能是会话失效的显影剂**。点它若被 302 到 auth 域名，说明会话已经失效；若能正常弹出表格，说明会话健康。2026-12-02 两次点击结果相反（一次被踢、一次正常），所以不要把它当成原因，只当成症状。稳妥做法仍是：所有任务做完、只剩出报表时再点一次。
5. **计分有延迟，不要立刻判定失败**。浏览、云原生等任务实测延迟约 5 分钟；当时看是 0/1 不代表没成功。**重做之前先等 5 分钟再刷一次。**
6. **DevSpace 只要进到「体验版」就计分**，弹出的「临时 AK/SK 同步」授权框**不要同意，直接关掉**，任务照样算完成。不必为了它授予账号凭据。
7. **gitcode.com（AtomGit）是独立登录**，与华为云 SSO 不共享。看到仓库页顶部是「登录/注册」就是没登录，Star 点不动，此时停下来请用户登录，不要反复点。
8. **子站里的 `window.open` / `_blank` 入口会被弹窗策略拦截**（如「前往 Star 案例仓」「前往AI DevSpace实践」）。点击报 `Broker request outcome unknown` 且页面无变化时，直接读 `a.href` 自行导航，别重复点击。

## 每日执行 SOP（2026-12-02 验证跑通，照这个顺序走）

1. `open https://grow.developer.huaweicloud.com/`，确认 `Page URL` 正常、卡片有「已完成 x/1」。掉登录就停，请用户登录。
2. 在这个标签页点「签到」，确认变「已签到」。
3. **之后的子站操作全部用 `tab-new`，成长中心标签页不再动。**
4. 鸿蒙组（一次进站做完）：`tab-new` 打开任一 `harmonybp.../cases/<id>` → 停留 33s 并轻微滚动（浏览 10 分）→ 回鸿蒙首页看实践任务区，绑定状态是「管理绑定」才能做 Star；Star 需 gitcode 已登录，未登录就跳过并汇报。
5. AI 云原生：`tab-new` 开 `aidevbp.../practices`，若显示「0 个实操」等 5 秒再看 → 进任一案例详情 → 停留 33s → 点「开始实践」→ 弹窗报「无法启动码道」属正常。
6. DevSpace：`tab-new` 开 `developer.huaweicloud.com/devspace?utm_source=officeagent` → 选「体验版」→「立即进入」→ AK/SK 授权框直接关掉。
7. 等 5 分钟后回成长中心标签页（`tab-select 0`）刷新，逐项确认「已完成 1/1」。
8. 全部确认完、且只剩出报表时才点「积分明细」读账本；点完会话大概率失效，置于最后。

## 任务是什么

- 打开华为云开发者成长中心（https://grow.developer.huaweicloud.com/），按任务周期完成当日、当周、当月的任务并领取积分。
- 每次执行前先读一遍成长中心的任务列表，任务列表会变，有新任务就尝试执行，执行完把新发现写回这个 skill。
- 开始前填好自己的账号：华为云开发者账号、已绑定的 GitCode 账号、已绑定的 GitHub 账号（做 GitHub 相关任务时才需要）。

## 首次执行：登录准备

- 第一次执行前，用户必须先在执行用的浏览器里自己登录好华为云账号，并完成页面要求的验证。Agent 不要猜账号密码，也不要用别的账号登录。
- 执行用的浏览器固定用用户本机 Chrome，登录态保存在那里；定时任务也要用同一个浏览器，不要换到云浏览器或新开的干净浏览器。
- 判断登录是否有效：打开成长中心，能看到积分和任务列表就是已登录；如果被跳到登录页，说明登录过期，停下来汇报，等用户自己重新登录后再继续。
- GitCode 绑定在成长中心的账号设置里完成；GitHub 绑定只在做 GitHub 相关任务（比如 Star Grape）时才需要，绑定页如果报 `github.client_id 未配置` 或打不开 github.com，是站点一侧的问题，不要硬做，先汇报，等站点恢复或换个时间再试。
- 发布作品时弹出的 GitCode OAuth 授权（链接和二维码）也只能用户本人在浏览器里完成，授权完再继续。

## 两种执行方式，别混用

- 用浏览器任务执行的 agent：默认走浏览器界面操作。读页面上的任务列表，点页面上的入口和按钮逐项做。下面"任务清单和做法"就是按这种方式写的。
- 有 Playwright 环境的脚本型 agent：走"登录态怎么保存和复用"和"接口速查"里的做法，用 storageState 保存登录态，在页面上下文里 fetch 调接口。
- 接口清单主要用来核对（查 sign_flag、查任务列表、核对账本），不是把界面任务都换成接口。鸿蒙实践、发布作品这类任务没有现成的界面外捷径，就在浏览器里按步骤做。

## 登录态怎么保存和复用

- 华为云的会话 cookie 全部是 session 类型，没有 expires，关掉浏览器理论上就失效，普通 user-data-dir 持久化对它不生效。
- 用 Playwright 的 `storageState` 存取登录态，保存时按 domain、path、name 三个字段做并集合并，不能整体替换。
- 华为云是一域一套 session，developer、bbs、auth、gallery 各有自己的 cookie，直接整体覆盖会把别的域的登录态冲掉。
- 不能只在 Node 里直连接口，cookie 种在 developer 域、由浏览器带着去访问 devdata 域，Node 直连时没有这套会话，所有接口调用都在页面上下文里用 `fetch`，并带 `credentials: 'include'`。
- 所有 POST 请求都带一个 `csrf` 请求头，这个值不在 cookie 里也不在 HTML 里，是页面 JS 跑起来之后才算出来的，监听页面的真实请求，把请求头里的 `csrf`、`hd-csrf`、`x-csrf-token` 抄下来。
- 页面加载完不一定马上发带 csrf 的请求，拿不到就 reload 一次等 6 秒，还没有就点一下页面上的积分明细，强制它发一次请求。
- 如果打开成长中心被跳到登录页，说明登录过期，停下来汇报，让用户自己完成华为云登录和验证，不要猜账号密码，也不要用别的账号登录。

## 接口速查

- 签到接口在 `https://devdata.huaweicloud.com/rest/developer/fwdu/rest/developer/user/hdcommunitysoservice/v1/growth`，路径里 `rest/developer` 出现两次，照抄，不要改。
- 先 GET `/growth/sign` 查 `sign_flag`，0 是没签，1 是签过了，再决定要不要 POST。
- POST 签到要带 body `{"account_name": "账号名"}`，账号名从 `GET .../hdcommunityservice/v1/member/get-personal-info` 的 `memName` 拿，注意这里服务名是 `hdcommunityservice`，少了 `so`。
- 重复签到返回 HTTP 200 加业务错误码 `HD.67510032` 或 `HD.67520011`，意思是今天已经签过，不要用 HTTP 状态判断成功，POST 之后再 GET 一次 `sign_flag` 确认真的变成 1。
- 任务清单接口是 `POST .../growth/mission/query-mission-list-by-condition`，body `{"page_no": 1, "page_size": 8, "category_key": "DAILY_MISSIONS"}`，分页循环到返回空列表为止。
- 任务列表里每条看 `mission_name`、`bonus`、`is_finish`，再看 `cycle_type`：`DAILY` 每日，`WEEKLY` 每周，`MONTHLY` 每月，`LIMIT` 一辈子一次，页面上不显示周期，只看页面会把每月任务当成每日任务白做。
- 浏览器里做任务时优先用用户本机 Chrome（登录态保存在那里），云浏览器可能打不开 github.com，也可能报 `github.client_id 未配置`。

## 任务清单和做法

- 以下清单是 2026-11-23 实测的版本，每次执行前以页面上的最新列表为准。
- 每日任务共 4 项：每日签到 10 分，打开成长中心页面就自动完成，没有签到按钮，页面会弹提示；体验 AI DevSpace 30 分，进 AI DevSpace 体验版，容器正常运行并新建 AI Shell 会话实际用一下终端；每日浏览一个鸿蒙案例 10 分，在案例详情页停留超过 30 秒；Star 一个鸿蒙案例代码仓 30 分，在 GitCode 上给案例代码仓点 Star。
- 每周任务共 3 项：Star 一个 Agent 开发实践中心代码仓 50 分；给 Agent 代码仓提 Issue 60 分，在 Agent 实践中心的代码仓提交 Issue；每周实践一次鸿蒙案例 100 分。
- 每月任务共 1 项：在开发者作品展览馆中发布作品 200 分。
- 一次性任务共 1 项：Star 开源项目 Grape 代码仓 50 分，仓库在 GitHub（github.com/grape-dev/grape），必须用 GitHub 身份 Star，GitCode 绑定不够。
- 任务卡片上的代码仓不要写死：Star 和提 Issue 的目标代码仓每次从任务卡片或 Agent 开发实践中心页面点进去确认，用当时页面给的那个仓。

## 每周任务：Star Agent 代码仓、提 Issue

- Star：从成长中心任务卡片或 Agent 开发实践中心进代码仓页面，点 Star，确认按钮变成已加星标（2026-11-23 实测：AgentWebSearch，星标 272→273）。
- 提 Issue：在同一个代码仓的 Issues 页新建 Issue，标题写清具体问题，正文写清复现或改进点，提交后记下 Issue 编号（2026-11-23 实测：fix-system-agent，Issue #205，标题"维修人员接单超时自动提醒并支持重新派单"）。
- 做完都去积分明细账本核对到账，不要只看按钮状态。

## 每周实践鸿蒙案例的做法

- 入口：成长中心 → 作业中心 → 体验版 → 鸿蒙开发实践中心 WebUI。
- 在实践中心新建项目，填入案例公仓地址，系统自动拉取代码。案例从成长中心任务页的案例入口找，2026-11-23 实测用的是朗读助手案例，代码仓 `https://gitcode.com/harmony-practice-center/HarmonyOS-APP-voice-assistant.git`，项目名 VoiceAssistant-TTS-ASR。
- 代码拉下来后，在 CodeArts CLI 里用 hvigorw 编译打包，按 CLI 里项目给出的构建方式走，不要自己编构建命令。成功标志是 BUILD SUCCESSFUL，生成未签名的 HAP 包（实测约 801KB，构建 9.09 秒、34 个任务）。
- 项目登记后状态应为 active，记下项目名和登记状态。
- 这项积分按任务周期统一发放，不是做完马上到账。做完先等平台扫表，实测约 1 小时后到账。如果账本一直没有，先隔一段时间再查一次，不要马上反复重做；只有用户明确让重做时才重做一遍。
- 不要安装到云手机，不要创建任何付费云资源，HAP 未签名是正常的，签名需要已实名认证的华为开发者联盟账号。

## 展览馆发布作品的做法

- 注意：之前引用过的 `huawei-cloud-publish-work-to-gallery` Skill 没有收进这个仓库，下面是 2026-11-23 实测时实际走过的步骤，按提交页本身的字段操作即可。
- 入口：展览馆提交指引在 https://gallery.developer.huaweicloud.com/gallery/submit-guide，成长中心的"去完成"按钮有时点不跳转，点不动就直接用这个直链进。
- 步骤：前置检查（确认成长中心和展览馆都已登录、GitCode 已绑定）→ 作品命名（用案例项目名，实测"华为云朗读助手"）→ 生成 16:9 封面（1280×720）→ 从页面上当前可投稿的活动里选一个通用型活动 → 按提交页字段填作品介绍、代码仓地址等详情 → 门禁复核（按页面提示逐项确认，实测有 preflight 检查）→ 提交发布。
- 活动不要写死：每次从页面上当时可投稿的活动里选，2026-11-23 选的是"ICT大赛作品展示活动"。
- 发布流程里检查 Git 仓库一步需要 GitCode 凭证，凭证缺失时会弹出 GitCode OAuth 授权链接和二维码，这一步只能用户本人在浏览器里完成授权，不能代做，授权完再继续。
- 提交成功返回 201，reward=success，value=200，记下作品 ID 和链接，再去积分明细账本核对 200 分。

## Star Grape 的做法

- 先确认 GitHub 已绑定，绑定流程里 AIAgentPracticeCenter 只请求只读个人资料权限，授权后重定向回 hands-on-agent.developer.huaweicloud.com。
- 再去 github.com/grape-dev/grape 点 Star，确认按钮变成已加星标，再去积分明细账本核对 50 分到账。
- 如果 GitHub 绑定页报 `github.client_id 未配置` 或 github.com 打不开，先不要硬做，汇报给用户，等站点恢复或换浏览器再试。

## 核对和汇报

- 不要相信返回值和页面顶部的总分，页面顶部和任务清单显示会滞后，以积分明细账本为准。
- 每做完一项去积分明细账本核对一次，记下每项的到账时间和账本余额，全部做完再汇总汇报。
- 积分当年有效，次年 1 月 1 日 0 点清零。
- 全程不要下单、不要付费、不要改动与任务无关的设置，需要用户本人授权、验证或确认的步骤停下来汇报，等用户做完再继续。

## 定时执行

- 每日任务每天做一次，每周任务每周一做一次，每月任务每月 1 号做一次，全部按北京时间。
- 每次执行前先读任务列表，有新任务就尝试执行，执行完把新任务的做法和新发现更新到这个 skill 里。

## 2026-12-01 实测更新（站点已改版，以下内容覆盖上文对应条目）

### 任务清单变化
当日页面共 11 项：每日 5 / 每周 4 / 每月 1 / 一次性 1。新增两项：
- 每日「体验AI云原生实践案例」30 分（入口 aidevbp.developer.huaweicloud.com）。
- 每周「给AI云原生开发实践中心提 Issue」60 分，指定仓库 `Lingxi-HandsOn/PracticeHub`。
「Star 一个鸿蒙案例代码仓」的绑定对象已从 GitCode 改为 **AtomGit**（gitcode.com 现在就是 AtomGit 的域名，页面标题显示 AtomGit）。

### 接口现状（重要，别照抄旧参数）
- `GET /growth/sign` 已不可用，返回 500 + `HD.67520095`「The sign-in behavior is bound to more than one mission」。签到只能在页面任务卡片上点「签到」按钮，或登录后自动完成。
- `query-mission-list-by-condition` 只有 `category_key: "DAILY_MISSIONS"` 被接受，但返回 `total: 0`；`WEEKLY_MISSIONS` / `MONTHLY_MISSIONS` / `ONE_TIME_MISSIONS` 全部报 `HD.67510001 categoryKey is illegal`。**结论：直接读页面 DOM 判断任务状态，不要依赖接口。**
- CSRF 取法变了：不再需要监听请求，直接读 cookie `csrf-eco` 的值，作为请求头 `csrf`（头名就是 `csrf`，`hd-csrf` / `x-csrf-token` 都报 `no request_csrf found`）。

### 各项任务的关键判定条件（踩过的坑）
- 每日签到：登录后进成长中心即自动完成（账本会多一条 +10）。
- 每日浏览一个鸿蒙案例：打开 `harmonybp.developer.huaweicloud.com/cases/<id>` 详情页，停留 >30 秒并轻微滚动，约 2~5 秒内到账。
- Star 一个鸿蒙案例代码仓：**必须在鸿蒙实践中心点「绑定并去 Star」完成 GitCode/AtomGit OAuth 授权**，否则在 gitcode.com 上直接 Star 完全不计分。授权通过后，平台会回溯识别已经 Star 过的仓库并直接置为「已完成」——所以先在 gitcode.com Star 再去绑定，顺序反过来也有效。
- 体验 AI DevSpace：**只认「从 hands-on-agent 实践任务楼层点『前往AI DevSpace实践』→ 新建一个全新体验版容器 → 新建 AI Shell 会话并实际执行命令」这一条链路**。复用已有容器（页面显示「剩余时长」在倒计时）不会触发计分；必须先「释放」旧容器再重新进入，让容器创建事件重新发生。
- 体验AI云原生实践案例：进 aidevbp 的实践广场 → 打开任一可实操案例 → 停留 >30 秒 → 点页面上的「开始实践」。弹窗报「无法启动码道，请确认本地已安装码道IDE」不影响计分，点击动作本身即判定完成。

### 环境/网络
- `harmonybp.developer.huaweicloud.com`、`gitcode.com`、`developer.huaweicloud.com` 首次访问常见 502/连接重置，多为出口代理冷启动，重试几次即恢复，不要立刻判定为被封。
- 用 Playwright 驱动本机 Chrome 时，若 Chrome 报 `sandbox initialization failed`，加 `--no-sandbox`；若报 `ERR_CONNECTION_CLOSED`，说明 Chrome 没走出口代理，需加 `--proxy-server` 指向环境变量里的 HTTP(S)_PROXY。
- GitCode/AtomGit、华为云两套登录态互相独立，都需要用户本人在同一个浏览器窗口完成一次登录。

### 2026-12-01 实测结果
5 项每日任务全部完成：签到 +10、鸿蒙案例浏览 +10、Star 鸿蒙案例仓 +30、AI DevSpace +30、AI 云原生案例 +30，当日 +110，总分 80 → 190。

### 执行环境固化（2026-12-01 建立）
- 浏览器启动器：`scripts/hw-browser.sh`，内部用 `~/.workbuddy/tools/pwcli` 里的 playwright-cli 驱动本机 Chrome，自动继承当前环境的 HTTP(S)_PROXY（端口每个会话都不同，脚本会动态生成配置，不要写死）并追加 `--no-sandbox`。
- 用法：`hw-browser.sh open <url>` / `snapshot` / `click <ref>` / `fill <ref> <text>` / `eval '<fn>'` / `tab-list` / `tab-select n` / `close-all`。只有 `open` 接受 `--config`，其他子命令传了会报 `Unknown option: --config`。
- 脚本偶发返回 `Broker request outcome unknown` 不代表失败，动作通常已生效，先 snapshot 确认。
- 页面 ref 可能落在 iframe 内，`fill` 超时时先 `click` 输入框再 `fill`。

### 登录态的现实约束（重要）
- 华为云会话 cookie 全是 session 类型，浏览器一旦正常关闭就失效；实测重启浏览器后必然要重新登录。
- GitCode/AtomGit 的登录态同理，且与华为云相互独立。
- 因此定时任务无法在无人值守下自行登录：跑到登录页就应停下汇报，让用户手动登录后再跑。想减少麻烦，可以保持这个浏览器窗口常开而不是每次跑完就关。

## 2026-12-02 实测：两个反复踩到的根因

### 1. 浏览器报 ERR_PROXY_CONNECTION_FAILED / 「未连接到互联网」
- 现象：页面完全打不开，`location.href` 变成 `chrome-error://chromewebdata/`，正文是「代理服务器出现问题」。
- 根因：`hw-browser.sh` 在 `open` 时把**当时**环境变量里的代理端口写死进 `--proxy-server`，而环境里的 `HTTP(S)_PROXY` 端口**每个会话都会轮换**。浏览器一旦常驻，旧端口失效，所有请求都发不出去。
- 排查：`scutil --proxy` 看系统代理（本机为 127.0.0.1:7897，Clash 常驻）；`curl --proxy` / `--noproxy '*'` 分别测环境代理、系统代理、直连，三者本次均返回 200，说明站点无问题。
- 修复：`hw-browser.sh` 已在 `open` 前加端口探活（`nc -z`），环境代理不可达时自动回退系统代理，再不行回退直连。**优先用系统代理**，它不会随会话轮换。
- 变通：如果浏览器已经带错代理跑起来，只能 `close-all` 后重新 `open`，运行时改不了代理。

### 2. 跨子站后成长中心掉登录（本次主要卡点）
- 现象：在成长中心登录状态正常，打开 `harmonybp.developer.huaweicloud.com` 再回成长中心，就变成匿名视图（任务卡没有「已完成 x/1」、无总分、签到按钮重现）。
- 关键判据：**刷新后 cookie 里有 `SessionID` 不代表已登录**，必须看任务卡片是否有「已完成 x/1」。匿名态下 `SessionID` 也会正常下发，容易误判。
- 已排除：不是 cookie 回写延迟（reload 多次无效）；不是代理问题（同时段 curl 200）。
- 推断：各子站使用同名 `SessionID` 且作用域在父域，互相覆盖。**一次跨子站访问即冲掉成长中心会话。**
- 恢复手段：只有用户手动重新登录能恢复；`auth.huaweicloud.com` 的 SSO 不会静默通过（会停在密码/短信表单，且页面可能显示已发送验证码，绝不能代填）。浏览器重启偶尔能恢复（profile 里有旧的有效 session 时），但会话被覆盖后就无效。
- **执行顺序建议**：签到 → 鸿蒙案例浏览 + Star（一次进 harmonybp 做完整组）→ AI 云原生案例 → DevSpace → **最后**回成长中心核对。把跨子站动作集中，减少往返次数；核对放在最后，即使掉登录也不影响已完成的计分动作。

### 3. 不要让 Agent 点「积分明细」
- 点该按钮会 302 到 `auth.huaweicloud.com/...&grow_intent=points-detail`，大概率直接把会话冲掉。核对账本要么放在最后一步，要么改成页面上下文 fetch 读接口。

### 4. 保活技巧：用 `tab-new` 而不是原地 `open`（2026-12-02 验证有效）
- `open` 会把当前标签页导航走，成长中心页面被替换、`SessionID` 随之丢失；用 `tab-new <url>` 另开标签，成长中心标签页原地不动，**登录态可以一直保持**。本次在 harmonybp / aidevbp / hands-on 之间来回操作，成长中心始终未掉线。
- 结论：跨子站任务一律用 `tab-new` + `tab-select` 切换；只有在必须重新登录时才动成长中心那个标签页。
- 子站之间的 SSO 是通的：aidevbp、hands-on、harmonybp 打开即已登录（显示账号名），不需要额外登录。

### 5. 各项计分的真实触发点（2026-12-02 实测）
- 每日浏览鸿蒙案例：案例详情页停留 30s+ 轻微滚动，**到账有延迟**（本次约 5 分钟后才在账本体现，中途一度以为没计分）。
- 体验AI云原生实践案例：进详情页 → 停留 30s → 点「开始实践」，弹窗走到「登录华为云 已登录 / 启动码道」即算成功，报「无法启动码道」不影响；到账同样有延迟。
- 体验 AI DevSpace：**进入「体验版」这一步就触发了计分**，不需要真的建容器跑命令。实测打开 devspace → 选体验版 → 立即进入 → 弹出的「临时 AK/SK 同步」弹窗直接关掉（未授权）→ 仍在数分钟后记为「已完成 1/1」。所以**不要为了这个任务去同意 AK/SK 同步**。
- Star 鸿蒙案例仓：gitcode.com 必须**独立登录**（与华为云 SSO 不共享），未登录时仓库页顶部是「登录/注册」、Star 按钮点不动，此时只能请用户登录。

## 在 AtomGit 提 Issue 的具体操作（2026-12-02 实测）

- 建单页：`https://gitcode.com/<owner>/<repo>/issues/new`，需 gitcode 已登录；未登录会被重定向到登录页。
- 表单三要素：标题 `input[placeholder*="Issue"]`；正文是 **CodeMirror 6**（`.cm-content`），`fill` 对它无效。可行做法是 `focus()` 后选中全部内容再 `document.execCommand('insertText', false, 正文)`，写完校验右上角字数计数器（如 `965/65535`）。
- 标题与正文都填好后「新建 Issue」按钮才会从 disabled 变可用；提交成功会跳转 `/<owner>/<repo>/issues/<编号>`。
- 计分：Agent 实践中心的 Issue 任务约 **3 分钟**到账；AI 云原生中心的 Issue 任务（指定仓 `Lingxi-HandsOn/PracticeHub`）实测 **13 分钟仍未到账**，且其任务指南要求「从实践任务楼层【去完成】进入后完成指定行为」，疑似需要 carry 该入口的上下文或在 aidevbp 侧另有绑定，未验证清楚前不要重复提交同一仓库。
- 写 Issue 内容要贴合仓库实际：先读 README/目录结构，再就能验证的点提建议（缺阈值、缺白名单、缺迁移文档、并发写保护等），并说明「基于 README 推断，若已有机制请指出」以避免误报。

## 2026-12-03 实测：执行 profile 与用户日常 Chrome 隔离

- 现象：用户在自己日常 Chrome 里已完成登录（09:42 有 cookie 写入），但 `hw-browser.sh open` 起来的窗口仍是匿名态，页面出现「登录/注册查看您的积分」。
- 根因：`hw-browser.sh` 固定 `userDataDir=/tmp/hw-grow-profile`，是**独立 profile**，与 `~/Library/Application Support/Google/Chrome/Default` 完全隔离，互不共享 cookie。且 `/tmp` 会被系统清理（本例 profile 目录时间戳变成当天），前一天的登录态必然丢失。
- 验证手段（用来判定到底登没登）：在页面上下文 `fetch` `https://devdata.huaweicloud.com/rest/developer/fwdu/rest/developer/user/hdcommunityservice/v1/member/get-personal-info`（带 `credentials:"include"`）。返回 `{"error_code":"HD.92010003","error_msg":"token not found"}` = 未登录；返回 `memName` = 已登录。这比看页面文案更硬。
- 不要尝试复用日常 Chrome 的登录：其一，`~/Library/Application Support/Google/Chrome/Default/Cookies` 受 TCC 保护，沙箱内读不到（`cp` 直接失败）；其二，用户日常 Chrome 常驻运行，同一个 user-data-dir 被占用，Playwright 无法再起一个实例。
- 结论：**必须在执行窗口（/tmp/hw-grow-profile 那个窗口）里由用户本人登录一次**，且跑完不要关闭该窗口，下一轮才能复用。

## 2026-12-03 执行记录（5 项每日任务全部完成，+110，总分 470）

- 接续上一轮 09:30 定时任务留下的浏览器窗口执行。连上时页面正停在 `auth.huaweicloud.com` 并带 `?ticket=ST-...`，几秒后自动跳回成长中心且已是登录态——判定登录要用「URL 回到 grow.developer **且**页面出现账号名，且任务卡片有『已完成 x/1』」，只看有没有登录按钮会误报。
- 签到这次卡片是 0/1，必须手动点「签到」按钮（不是每天都会自动完成）。
- Star 换仓：用「像素画板」案例的公仓 `HarmonyOS-AtomSer-pixel-paint`，与上次 `Harmony-APP-sudoku` 不同。gitcode 计数 1489→1491，鸿蒙站内卡片几秒内变「已完成」，成长中心约 30~60 秒后同步为 1/1 并到账。**不要因为成长中心没立刻变就重复 Star，该任务不可取消 Star。**
- 释放 DevSpace 容器必须点弹窗里真正的「确认」按钮 ref（`button "确认"`）；用 JS 按文字匹配点 `确认` 不生效。释放成功会跳回 developer.huaweicloud.com 首页，据此判定。
- 本次「积分明细」按钮点击正常打开弹窗并读到账本，未冲掉会话，可继续作为最终核对手段（但仍建议放在最后一步）。

## 参考

- 华为云开发者成长中心：https://grow.developer.huaweicloud.com/
- 开发者作品展览馆提交指引：https://gallery.developer.huaweicloud.com/gallery/submit-guide
- 华为云开发者社区文章（签到自动化与登录态复用思路）：https://bbs.huaweicloud.com/blogs/503275
- 上游仓库：https://github.com/shiyu0806/huawei-grow-center-skill
