{
  fetchFromGitHub,
  melpaBuild,
}:
melpaBuild {
  pname = "ox-moinmoin";
  version = "20261122";
  src = fetchFromGitHub {
    owner = "derfian";
    repo = "org-moinmoin";
    rev = "54bcc7f899b184282b9b57e00ae1bd5c81def8ec";
    sha256 = "sha256-XCGtYtlbAuTQN6d7OirtdAAHnioHqcvAOoWfZLxGM8U=";
  };
}
