function num(e, k,  s) { if (match(e, "\"" k "\": *[0-9.eE+-]+")) { s = substr(e, RSTART, RLENGTH); sub(/.*: */, "", s); return s + 0 } return 0 }
{ s = $0
  while (match(s, /"[A-Za-z0-9._:-]+": *\{"inputTokens": *[0-9]+[^}]*\}/)) {
    e = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
    name = e; sub(/": *\{.*/, "", name); sub(/^"/, "", name)
    if (name != m || (e in seen)) continue
    seen[e] = 1; n++
    X[n,1] = num(e,"inputTokens")/1e6; X[n,2] = num(e,"outputTokens")/1e6; X[n,3] = num(e,"cacheReadInputTokens")/1e6; X[n,4] = num(e,"cacheCreationInputTokens")/1e6; Y[n] = num(e,"costUSD")
  } }
END {
  if (n < 5) { print "NA"; exit }
  for (i = 1; i <= 4; i++) { for (j = 1; j <= 4; j++) { t = 0; for (k = 1; k <= n; k++) t += X[k,i]*X[k,j]; N[i,j] = t } t = 0; for (k = 1; k <= n; k++) t += X[k,i]*Y[k]; N[i,5] = t }
  for (i = 1; i <= 4; i++) {
    p = i; for (r = i+1; r <= 4; r++) if (N[r,i]^2 > N[p,i]^2) p = r
    if (N[p,i]^2 < 1e-18) { print "NA"; exit }
    if (p != i) for (j = 1; j <= 5; j++) { t = N[i,j]; N[i,j] = N[p,j]; N[p,j] = t }
    for (r = 1; r <= 4; r++) if (r != i) { f = N[r,i]/N[i,i]; for (j = 1; j <= 5; j++) N[r,j] -= f*N[i,j] }
  }
  for (i = 1; i <= 4; i++) { c[i] = N[i,5]/N[i,i]; if (c[i] < -0.001) { print "NA"; exit } if (c[i] < 0) c[i] = 0 }
  for (k = 1; k <= n; k++) { t = 0; for (i = 1; i <= 4; i++) t += X[k,i]*c[i]; d = t - Y[k]; if (d < 0) d = -d; q = Y[k] > 0.05 ? Y[k] : 0.05; if (d/q > 0.03) { print "NA"; exit } }
  printf "%.4f %.4f %.4f %.4f\n", c[1], c[2], c[3], c[4]
}
