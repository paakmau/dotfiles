$env.EDITOR = "hx"
$env.VISUAL = "hx"
$env.CPM_SOURCE_CACHE = ($env.XDG_CACHE_HOME? | default ($nu.home-dir | path join ".cache") | path join "CPM")
