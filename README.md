# infrastructure

クラウドインフラを Terraform で管理するリポジトリのテンプレート。
規約・スキル・CI はクラウドに依存せず、依存する部分は `cloud-profiles/` に分けてある。

レイヤ構成は
[terraform-example-foundation](https://github.com/terraform-google-modules/terraform-example-foundation)
のステージ設計に倣う。あちらは Google Cloud 向けのブループリントだが、借りているのは
「何を別の state に分けるか」という分割の考え方なので、クラウドを問わず成り立つ。
ステージごとの責務は
[.claude/rules/terraform-layers.md](.claude/rules/terraform-layers.md) にある。

## 構成

`terraform/` 配下の各ディレクトリが 1 つのレイヤ。レイヤは独立した root module で、
自分の state と、apply 順序上の位置を持つ。レイヤを分ける基準は「変更の頻度が違うこと」で、
プラットフォーム側の都合で変わるものとアプリの都合で変わるものを同じ state に置かない。

**state を持たないレイヤ（バックエンドを作るレイヤ）から順に apply する。**

現在のレイヤ一覧と各レイヤの責務、レイヤを増やすときの手順は
[.claude/rules/terraform-layers.md](.claude/rules/terraform-layers.md) にある。組織ポリシー、
環境分離、ネットワーク、アカウント作成をそれぞれレイヤに分ける構成も、その中で扱っている。

一覧をここに複製しない。`ls terraform/` で分かることであり、二重に書けば必ず片方が古くなる。

## セットアップ

### 1. ツールを入れる

[mise](https://mise.jdx.dev/) が Terraform / tflint / yamllint を
`.mise.toml` に固定したバージョンで取得する。

```bash
mise install
```

`mise.lock` が各プラットフォームのダウンロード URL と SHA256 を持っており、`mise install`
はこれと照合する。バージョンを上げたら `mise lock` を実行してコミットする。

### 2. クラウドを選んで配置する

`cloud-profiles/` に Google Cloud と AWS を用意してある。1 つ選ぶと、Terraform の雛形と
tflint 設定と IAM ルールが配置され、プロジェクト名と state のバケット名が置き換わる。

```bash
mise run setup <google-cloud|aws> <プロジェクト名> --state-bucket <バケット名>
```

`--state-bucket` を省くと `CHANGE-ME-tfstate` のまま残るので、後で `backend.tf` を直す。
配置後に `cloud-profiles/` を削除する。他のクラウドを足す場合は
[cloud-profiles/README.md](cloud-profiles/README.md) を参照。

### 3. エージェント設定を確認する

規約とスキルは `.claude/` にあり、追加の手順は要らない。外部に依存するものは 2 つで、
どちらもリポジトリを trust した時点で有効になる。

| 宣言先 | 依存 | 用途 |
| --- | --- | --- |
| `.mcp.json` | `terraform-mcp-server` | provider のバージョンとリソーススキーマの参照 |
| `.mcp.json` | `context7` | ライブラリと CLI のドキュメント参照 |
| `.claude/settings.json` | `superpowers` プラグイン | 設計 → 実装計画 → 実行のワークフロー |

`terraform-mcp-server` は Docker、`context7` は npx で起動する。プラグインは初回に
インストールを促される。

### 4. 残りの説明文を書き換える

`setup` が置き換えるのは見出しと名前だけ。`README.md` と `.claude/CLAUDE.md` の説明文は
手で直す。

### 5. ローカル設定を作る

`.mise.local.toml` を作成する。このファイルは `.gitignore` 済みでコミットされない。

```toml
[env]
TF_VAR_state_bucket_name = "<backend.tf の bucket と同じ値>"
```

クラウドの認証情報や、プロジェクト ID・リージョンのような環境依存値もここに置く。
既定値を持たない変数は `variables.tf` で分かるので、そこを見て `TF_VAR_*` を並べる。

AWS のリージョンだけは `TF_VAR_region` ではなく `AWS_REGION` で渡す。backend も同じ値を
必要とするが、backend ブロックは変数を解決できないため、provider と backend が共通で
読める環境変数に寄せてある。

backend が参照するバケット名は各層の `backend.tf` に直接書く。

## ローカル検証

初回のみ、tflint プラグインと provider を取得する。

```bash
tflint --init
mise run init
```

`mise run init` は `-backend=false` なのでクラウドには接続しない。以降は次の 1 つで、
全レイヤの整形確認 / validate / tflint と、YAML の lint が回る。

```bash
mise run verify
```

整形の差分が出たら書き込んでから再実行する。

```bash
mise run format
```

Claude Code からは `/terraform-verify` が同じ `mise run verify` を呼ぶ。レイヤ名を
どこにも書いていないので、レイヤを増やしても手を入れる必要はない。

## 依存の固定

取得するものは、その仕組みが許す最も強い形で固定してある。

| 対象 | 固定方法 | 記録先 |
| --- | --- | --- |
| Terraform / tflint / yamllint | プラットフォーム別の SHA256 | `mise.lock` |
| Terraform provider | プロバイダごとのハッシュ | 各層の `.terraform.lock.hcl` |
| terraform-mcp-server の Docker イメージ | マニフェスト index の digest | `.mcp.json` |
| tflint のルールセット | GitHub の artifact attestation を検証 | 各 `.tflint.hcl` の `signature` |
| GitHub Actions | コミット SHA | `.github/workflows/run-ci.yaml` |
| context7 の npm パッケージ | **バージョン番号のみ** | `.mcp.json` |

最後の 1 つだけハッシュで固定できない。`npx` に整合性検証を渡す口が無いため。npm の
公開済みバージョンは基本的に不変なので実害は小さいが、他と違って暗号的な検証は無い。

tflint のルールセットもハッシュは書けない。代わりに `signature = "attestation"` で、
想定した GitHub Actions のワークフローが生成した成果物であることを検証する。既定値の
`auto` は attestation が無いと PGP に落ちるので、明示して落ちないようにしてある。

### 更新

Dependabot が新しい版への PR を出すのは、GitHub Actions と Terraform provider だけ
（`.github/dependabot.yaml`）。次のものは Dependabot が対応していないので、手で上げる。

- Terraform / tflint / yamllint（`.mise.toml` と `mise.lock`）
- tflint のルールセット（各 `.tflint.hcl`）
- terraform-mcp-server の Docker イメージと context7 の npm パッケージ（`.mcp.json`）

## 初回構築

state の置き場が無い間はリモート backend を使えないため、bootstrap だけローカル state で
apply してから移行する。

1. 各層の `backend.tf` を実際のバケット名に書き換える
2. bootstrap の `backend` ブロックを一時的にコメントアウトし、`terraform init` / `apply`
3. コメントアウトを戻して `terraform init -migrate-state`。state がリモートへ移る
4. ローカルに残る `terraform.tfstate` と `terraform.tfstate.backup` を削除する

以降のレイヤは backend が使える状態なので、この手順は要らない。依存する順に
`init` して apply する。

## plan / apply

各層で `init` してから plan / apply する。

```bash
cd terraform/<layer>
terraform plan
```

destroy が並ぶ場合は apply せずに原因を調べる。

```bash
terraform apply
```

apply 後に差分が残っていないことを確認する。

```bash
terraform plan
```

**No changes** になれば完了。
