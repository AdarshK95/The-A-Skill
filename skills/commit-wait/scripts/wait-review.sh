#!/bin/bash
# Waits until a pull request has a review by one of the given logins on the given commit, then exits.
# Run in the background by /a:commit-wait; its exit wakes the agent. Writes no file.
# usage: wait-review.sh <host> <owner/repo> <pr number> <commit sha> <logins, comma separated> <interval s> <timeout s>
# Exit 0 + "review <id> <state>"   a matching review exists (the latest one is named)
# Exit 2 + "timeout after <s>s"     none within the timeout
# Exit 3 + "gh failed: <message>"   three gh calls in a row failed, or gh was failing when the time ran out
# Exit 4 + "usage: ..."             wrong arguments
usage() { echo "usage: wait-review.sh <host> <owner/repo> <pr> <sha> <logins> <interval s> <timeout s>"; exit 4; }
[ $# -eq 7 ] || usage
host=$1 repo=$2 pr=$3 sha=$4 logins=$5 interval=$6 timeout=$7
[[ $pr =~ ^[0-9]+$ && $interval =~ ^[0-9]+$ && $timeout =~ ^[0-9]+$ && $repo == */* && -n $sha && -n $host ]] || usage

# the logins as a list, spaces around commas removed
IFS=, read -r -a want <<< "$logins"
for i in "${!want[@]}"; do w=${want[$i]}; w=${w#"${w%%[! ]*}"}; want[$i]=${w%"${w##*[! ]}"}; done

start=$(date +%s); fails=0
while :; do
  # one line per review: id, login, commit, state (--paginate: every page, not only the first 30)
  out=$(gh api --paginate --hostname "$host" "repos/$repo/pulls/$pr/reviews" \
        --jq '.[] | [(.id|tostring), .user.login, .commit_id, .state] | @tsv' 2>&1); rc=$?
  if [ $rc -ne 0 ]; then
    fails=$((fails+1))
    [ $fails -ge 3 ] && { echo "gh failed: $(printf '%s\n' "$out" | tail -n 1)"; exit 3; }
  else
    fails=0; hit=
    while IFS=$'\t' read -r id login commit state; do
      [ "$commit" = "$sha" ] || continue
      for w in "${want[@]}"; do [ "$login" = "$w" ] && hit="$id $state"; done
    done <<< "$out"
    [ -n "$hit" ] && { echo "review $hit"; exit 0; }
  fi
  now=$(date +%s)
  if [ $((now - start)) -ge "$timeout" ]; then
    # time is up while gh is failing: report the failure, not a timeout
    [ $fails -gt 0 ] && { echo "gh failed: $(printf '%s\n' "$out" | tail -n 1)"; exit 3; }
    echo "timeout after ${timeout}s"; exit 2
  fi
  sleep "$interval"
done
