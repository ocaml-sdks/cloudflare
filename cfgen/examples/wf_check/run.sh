#!/bin/sh
# run.sh BASE_URL: drive wf_check (running in wrangler dev).
U=${1:-http://127.0.0.1:8804}
wait_for () { # wait_for ID STATUS_PREFIX
  for i in $(seq 1 40); do s=$(curl -s "$U/status?id=$1"); case "$s" in "$2"*) break;; esac; sleep 0.5; done; echo "$s"
}
id=$(curl -s "$U/start?item=book&flaky=1"); echo "order (flaky step): $id"
sleep 3  # local dev reports "running", not "waiting", during waitForEvent
echo "  before approval: $(curl -s "$U/status?id=$id")"
echo "  approve: $(curl -s "$U/approve?id=$id")"
echo "  after approval: $(wait_for $id complete)"
id=$(curl -s "$U/start?item=lamp&fatal=1"); echo "order (non-retryable failure): $id"
echo "  $(wait_for $id errored)"
id=$(curl -s "$U/start?item=chair"); echo "order (terminated while waiting): $id"
sleep 3
echo "  terminate: $(curl -s "$U/terminate?id=$id")"
echo "  $(wait_for $id terminated)"
