# 2022-2026 運動X科技預算小幫手

一頁式互動查詢工具，用於協助使用者判讀台灣運動科技相關預算的來源、執行程度、地方場域、學研/產業執行單位，以及協會在預算流中的角色。

## 正式準線

未來查核、部署與維護請以以下兩個位置為準：

- Public URL: `https://dinopeng.com/sporttech/`
- GitHub repo: `https://github.com/doublemoreart-dotcom/sporttech`

其他本機 `outputs/` HTML、早期 prototype、截圖與審查筆記都視為交付快照或舊資料，不作為正式來源。需要更新網站時，先修改本 repo，再同步與部署。

## 網站架構

```text
app/
  layout.tsx      全站 metadata、語系與字體設定
  budget-data.ts  預算項目、來源目錄、指標、分類與縣市資料
  page.tsx        一頁式互動查詢工具，含 preloading、篩選、預算項目清單與抽屜詳情
  globals.css     全站視覺樣式、preloading 與響應式版面
public/           favicon 與公開靜態素材
tests/            build 後 HTML 驗證
.openai/          Sites hosting 設定
worker/           vinext/hosting runtime 入口
```

目前的資料採「可公開辨識的預算項目」呈現，不把不同來源的總額直接相加。重點判斷如下：

- 46 億元是 2022-2026 跨部會政策總額，不是運動部單一預算。
- 協會多半是應用端、合作端或場域端，不一定是科技預算直接受補助者。
- 地方場域需要區分核定、決標、驗收、維運與實際使用。
- 運動項目預算表採運動項目聚合公開線索，方便查棒球、羽球、游泳等主題，但不代表單項運動已完成正式對帳。
- 尚未公開細目的計畫，以「待公開對帳」或「提案/爭取」處理。

## 本機版

本機版負責開發、預覽與驗證。可以保留安裝依賴、快取、build 產物和暫存檔。詳細維護規則請見 [`VERSIONING.md`](./VERSIONING.md)。

```bash
npm run dev
npm run build
npm test
npm run lint
```

本機可存在但不進 Git 的內容：

- `node_modules/`
- `.next/`
- `.vinext/`
- `.wrangler/`
- `dist/`
- `coverage/`
- `.env*`
- 暫存匯出或截圖

## Git 版控版

Git 版只追蹤可重建網站的來源與設定：

- `app/`
- `public/`
- `tests/`
- `.openai/`
- `package.json`
- `package-lock.json`
- `tsconfig.json`
- `next.config.ts`
- `vite.config.ts`
- `postcss.config.mjs`
- `eslint.config.mjs`
- `README.md`
- `VERSIONING.md`

目前工作流採「正式 repo 為 source of truth，`outputs/` 為本機交付快照」。建議 commit 節奏：

1. `scaffold site structure`
2. `build budget query assistant page`
3. `document local and git versioning`
4. `verify production build`

## 交付版

外層資料夾的 `outputs/` 用於存放給使用者看的交付檔，例如靜態說明、截圖或匯出版。它不屬於網站原始碼 repo。

目前常用交付入口：

```text
outputs/index.html
outputs/sporttech-budget-static-v2.html
outputs/github-pages/sporttech/index.html
outputs/assets/
```

舊資料判斷：

- 保留：`outputs/index.html`、`outputs/sporttech-budget-static-v2.html`、`outputs/github-pages/sporttech/index.html`，因為同步與部署流程仍會產生或使用它們。
- 可刪或封存：`outputs/sporttech-budget-static-prototype.html`、一次性 review notes、舊截圖與早期試作檔。
- 不要直接改：任何 `outputs/` 檔案都不應成為主要修改來源。

同步本機交付版與 GitHub Pages 靜態檔：

```bash
npm run sync
```

## 更新流程

這個專案採本機優先更新。日常調整時只更新 source 與本機靜態快照；收到明確「推 Git」或「部署」指令前，不進行 commit、push、登入或 token 建立。

`doublemoreart-dotcom/sporttech` 同時負責原始碼與正式網站，用兩個分支區分：

- `main`：原始碼、測試與更新工具。更新 `main` 不會改變正式網站。
- `gh-pages`：由 `npm run deploy:pages` 產生的靜態網站。GitHub Pages 會把它直接發布到 `https://dinopeng.com/sporttech/`，**更新這個分支就是上線**。

舊的 `dinopeng-com` 主站已停止發布，不需要再同步。網域、`CNAME` 與 DNS 由首頁 repo 管理，不在本 repo 變更。

### 1. 本機審查

每次修改畫面、資料或互動後先跑：

```bash
npm run update:local
```

這會依序重產 favicon 與社群分享縮圖、執行 lint、build、測試、同步本機靜態快照，並驗證靜態版是否保留互動所需的標記、相對素材路徑、響應式主視覺、社群轉發 metadata 與 fallback script，最後列出 `git status -sb`、`git diff --stat` 與本機審查檔案位置。

若只想單獨重產 favicon 與社群縮圖：

```bash
npm run assets:social
```

不要把 `npm run check`、`npm run sync` 或手動複製輸出檔並行執行；先讓資產生成與檢查完成，再同步靜態輸出，才能避免舊 build、舊素材或半套 HTML 被推到 GitHub Pages。

可單獨檢查靜態輸出：

```bash
npm run verify:static
```

本機審查入口：

```text
../../outputs/sporttech-budget-static-v2.html
```

每次改到 header、menu、section 間距、preloading、GSAP 或 fallback script，請直接刷新檢查以下錨點。靜態版不會 hydrate React，因此 menu active、hash 對位、抽屜與篩選都必須由 fallback script 正常接手：

```text
../../outputs/sporttech-budget-static-v2.html#overview
../../outputs/sporttech-budget-static-v2.html#query
../../outputs/sporttech-budget-static-v2.html#sports
../../outputs/sporttech-budget-static-v2.html#sources
```

若 in-app browser 已開著舊檔，請硬刷新；不要只看目前停留畫面，因為瀏覽器可能保留舊的 hash 位置或舊 fallback script。

正式站發布來源：

```text
../../outputs/github-pages/sporttech/index.html
```

### 2. 更新原始碼

只有收到明確「推 Git」指令才進行。從最新的 `main` 建立分支並開 PR，合併前須取得使用者同意：

```bash
git fetch origin
git switch -c <branch> origin/main
git status -sb
git diff --stat
git add <changed files>
git commit -m "<message>"
git push -u origin <branch>
```

合併到 `main` 只更新原始碼，不會更新 `https://dinopeng.com/sporttech/`。推送前先確認遠端是否有新 commit；不要 force push。

### 3. 發布正式網站

只有收到明確「部署」指令才進行。`deploy:pages` 會**不經 PR 直接上線**，執行前必須先確認本機畫面、互動與 RWD，並確定原始碼已合併到 `main`：

```bash
git switch main
git pull --ff-only origin main
npm run update:deploy
```

`update:deploy` 會先執行檢查、測試與靜態輸出驗證，全部通過才呼叫 `deploy:pages` 更新 `gh-pages`；它不會自動 commit 原始碼，也不會 force push。若過程中重新產生了 `public/` 內的素材，請另外開 PR 更新 `main`。

### 4. 確認正式網站

發布後不要只看 HTTP 200，請確認正式網址與 `gh-pages` 一致：

```bash
npm run status:public
npm run verify:public
```

- `status:public` 依序檢查 source `main`、`gh-pages` 與正式網址，並指出哪一層還是舊版。`main` 已是新版但 `gh-pages` 還舊，代表尚未發布。
- `verify:public` 讀取遠端 `gh-pages` 的固定 commit，確認必要標記，再比對正式網址的 HTML 是否完全相同。快取尚未更新時會短暫重試，可用 `VERIFY_PUBLIC_RETRIES` 與 `VERIFY_PUBLIC_RETRY_DELAY` 調整。

若要指定剛發布的 commit：

```bash
npm run verify:public -- --ref=<gh-pages-commit>
```

若正式網址仍是舊版，先確認 GitHub Pages build 是否完成，再查看快取：

```bash
curl -L -I https://dinopeng.com/sporttech/
```

`last-modified`、`etag` 與 `age` 仍是舊值時，通常是 GitHub Pages/Fastly 快取尚未過期。

### 5. 回退

使用保留歷史的方式回退，不要 `git reset --hard` 或 force push：

- 還沒 commit：`git restore <file>`。
- 已 commit、還沒 push：`git reset --soft HEAD~1`，保留修改內容。
- 已合併到 `main`：建立 Revert PR。
- 已發布到正式網站：先以 Revert PR 恢復 `main`，取得使用者同意後重新執行 `npm run update:deploy`，再執行 `npm run verify:public`。

本專案原始碼位置：

```text
/Users/dino/Documents/Codex/2026-07-13/referenced-chatgpt-conversation-this-is-untrusted/work/sporttech-budget-map
```
