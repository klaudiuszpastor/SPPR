ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BR_VERSION="${BR_VERSION:-2025.02.21}"
IMAGE="${IMAGE:-router-br:$BR_VERSION}"

die() { echo "ERROR: $*" >&2; exit 1; }
