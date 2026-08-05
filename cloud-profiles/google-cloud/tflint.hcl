plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "google" {
  enabled = true
  version = "0.39.0"
  source  = "github.com/terraform-linters/tflint-ruleset-google"

  # 既定の auto は attestation が無ければ PGP へ落ちる。証明の無い成果物を拒む
  signature = "attestation"
}
