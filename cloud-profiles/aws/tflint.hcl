plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "aws" {
  enabled = true
  version = "0.48.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"

  # 既定の auto は attestation が無ければ PGP へ落ちる。証明の無い成果物を拒む
  signature = "attestation"
}
