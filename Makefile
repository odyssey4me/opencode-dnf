KEEP_VERSIONS ?= 1
WORK_DIR ?= _work
SITE_DIR ?= _site

.PHONY: lint build test serve clean

lint:
	python3 -m py_compile scripts/rewrite-repodata.py scripts/fetch-upstream.py
	python3 -m compileall -q scripts/
	@command -v actionlint >/dev/null && actionlint .github/workflows/*.yml || echo "skip: actionlint not installed (gh extension or binary)"

build:
	@command -v createrepo_c >/dev/null || { echo "Installing createrepo_c..."; sudo dnf install -y createrepo_c zstd; }
	python3 scripts/fetch-upstream.py --keep $(KEEP_VERSIONS) --work-dir $(WORK_DIR)
	scripts/build-repodata.sh x86_64 $(WORK_DIR) $(SITE_DIR)
	scripts/build-repodata.sh aarch64 $(WORK_DIR) $(SITE_DIR)
	@echo "Built $(SITE_DIR)/ — serve with: make serve"

test: build
	@echo "Validating with dnf (Fedora + podman)..."
	@python3 -m http.server 8000 --directory $(SITE_DIR) & echo $$! > /tmp/opencode-dnf-http.pid; sleep 2; \
	if command -v dnf >/dev/null; then \
	  dnf --repofrompath=test,http://127.0.0.1:8000/fedora/45/x86_64 --setopt=test.gpgcheck=0 --setopt=test.repo_gpgcheck=0 makecache && \
	  dnf --repofrompath=test,http://127.0.0.1:8000/fedora/45/x86_64 --setopt=test.gpgcheck=0 list available > /tmp/dnf-list.txt && grep -q opencode /tmp/dnf-list.txt && echo "DNF OK (native)" || (cat /tmp/dnf-list.txt; exit 1); \
	else \
	  podman run --rm --add-host=host.docker.internal:host-gateway -v $(PWD)/$(SITE_DIR):/site:ro registry.fedoraproject.org/fedora:45 bash -c "dnf --repofrompath=test,http://host.docker.internal:8000/fedora/45/x86_64 --setopt=test.gpgcheck=0 --setopt=test.repo_gpgcheck=0 makecache && dnf --repofrompath=test,http://host.docker.internal:8000/fedora/45/x86_64 --setopt=test.gpgcheck=0 list available > /tmp/dnf-list.txt && grep -q opencode /tmp/dnf-list.txt && echo DNF OK"; \
	fi; \
	kill $$(cat /tmp/opencode-dnf-http.pid) || true

serve:
	python3 -m http.server 8000 --directory $(SITE_DIR)

clean:
	rm -rf _work _site
