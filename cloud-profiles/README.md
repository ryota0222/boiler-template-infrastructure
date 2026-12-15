# cloud-profiles

クラウドに依存する部分だけをここに分けてある。テンプレートから始めるときに 1 つ選んで
配置し、このディレクトリごと削除する。

## 中身

各プロファイルは 3 つを持つ。

| ファイル | 配置先 |
| --- | --- |
| `terraform/` | リポジトリルートの `terraform/` |
| `tflint.hcl` | リポジトリルートの `.tflint.hcl` |
| `rules/*.md` | `.claude/rules/` |

## 配置

Google Cloud の場合。

```bash
cp -R cloud-profiles/google-cloud/terraform ./terraform
cp cloud-profiles/google-cloud/tflint.hcl ./.tflint.hcl
cp cloud-profiles/google-cloud/rules/*.md ./.claude/rules/
rm -rf cloud-profiles
```

AWS の場合。

```bash
cp -R cloud-profiles/aws/terraform ./terraform
cp cloud-profiles/aws/tflint.hcl ./.tflint.hcl
cp cloud-profiles/aws/rules/*.md ./.claude/rules/
rm -rf cloud-profiles
```

配置の前は、`mise run verify`・`mise run format`・`mise run init` がこのディレクトリの
`terraform/` を対象にする。プロファイルを直したときは、配置せずにそのまま検査できる。

配置後に `backend` の設定を実際の値へ書き換える。両プロファイルとも
`CHANGE-ME-tfstate` を置いてある。

## 他のクラウドを使う場合

`aws/` を雛形にして 3 点を差し替える。

1. `terraform/*/main.tf` の `required_providers` と `provider` ブロック
2. `terraform/bootstrap/` の state 置き場のリソース
3. `rules/` の IAM ルール。`.claude/rules/iam-least-privilege.md` が原則を持つので、
   そのクラウド固有の資源名と落とし穴だけを書く

`.claude/` のそれ以外、`.mise.toml`、`.yamllint.yaml`、CI はクラウドに依存しない。
