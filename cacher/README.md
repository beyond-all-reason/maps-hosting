cacher
======

Testing
-------

Create `.envrc` with env variables set:

```
export CF_ACCOUNT_ID=
export CF_R2_BUCKETS=
export CF_R2_ACCESS_KEY_ID=
export CF_R2_ACCESS_KEY_SECRET=
export CF_KV_NAMESPACE_ID=
export CF_KV_API_TOKEN=
export PYSMF_PATH=
export SANDBOX_BIN=
```

and source. `PYSMF_PATH` should point to the vendored `pysmf/pysmf.py`, with its
dependencies installed, and `SANDBOX_BIN` can point to `./noop-sandbox.sh` for
local runs (in Cloud Run it points to `/usr/local/gcp/bin/sandbox`), e.g.:

```
uv venv --python /usr/bin/python3 --system-site-packages pysmf/.venv
uv sync --project pysmf --locked --no-install-project --no-dev
source pysmf/.venv/bin/activate
export PYSMF_PATH="$PWD/pysmf/pysmf.py"
export SANDBOX_BIN="$PWD/noop-sandbox.sh"
```

Run app with `npm start`.

To test caching from spring files (requires `SPRINGFILES_FALLBACK=true`, otherwise
map sync requests are ignored):

```
echo '{"category":"map","springname":"Angel Crossing 1.4"}' | base64 -w 0 | jq -R '{"message": {"attributes": {"requestType": "SyncRequest"}, "data": .}}' | curl -X POST -d @- http://localhost:8080/cache
```

To test uploading from GCS bucket:

```
echo '{"name":"map.sd7","bucket":"gcs-bucket-name"}' | base64 -w 0 | jq -R '{"message": {"attributes": {"eventType": "OBJECT_FINALIZE", "payloadFormat": "JSON_API_V1"}, "data": .}}' | curl -X POST -d @- http://localhost:8080/upload
```

To test engine sync:

```
echo '{"category":"engine","windows64":{"url":"https://github.com/beyond-all-reason/RecoilEngine/releases/download/2025.01.5/spring_bar_.rel2501.2025.01.5_windows-64-minimal-portable.7z"}, "linux64":{"url":"https://github.com/beyond-all-reason/RecoilEngine/releases/download/2025.01.5/spring_bar_.rel2501.2025.01.5_linux-64-minimal-portable.7z"}}' | base64 -w 0 | jq -R '{"message": {"attributes": {"requestType": "SyncRequest"}, "data": .}}' | curl -X POST -d @- http://localhost:8080/cache
```

Publishing
----------

To update already configured Cloud Run cacher instance:

```
podman build --pull=always --format=docker .. -f Dockerfile -t europe-west1-docker.pkg.dev/$PROJECT_ID/main/cacher
podman push europe-west1-docker.pkg.dev/$PROJECT_ID/main/cacher
cd ../infra
pulumi up -s {dev|prod}
```

You can also use

```
gcloud --project=$PROJECT_ID run deploy cacher --region=europe-west1 --image europe-west1-docker.pkg.dev/$PROJECT_ID/main/cacher:latest
```

but it will cause some diffs for pulumi.
