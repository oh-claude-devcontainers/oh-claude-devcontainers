# Merge devcontainer.json patches into a target. Run with: jq -s -f merge.jq --argjson editors '[]' P1 ... TARGET
# Input (slurp): [patch1, ..., patchN, target]. Patches merge strictly (differing scalars fail).
# Target merges last and wins on scalars. Objects merge by key, arrays union with first-seen order.
# $editors: keep only these keys under .customizations; [] keeps all.

def union($a; $b):
  reduce $b[] as $x ($a; if index([$x]) then . else . + [$x] end);

def dm($strict; $path; $a; $b):
  if ($a | type) == "object" and ($b | type) == "object" then
    reduce ($b | keys_unsorted[]) as $k ($a;
      .[$k] = (if has($k) then dm($strict; $path + [$k]; .[$k]; $b[$k]) else $b[$k] end))
  elif ($a | type) == "array" and ($b | type) == "array" then
    union($a; $b)
  elif $a == $b or ($strict | not) then $b
  else error("conflict at \($path | join(".")): \($a | tojson) vs \($b | tojson)")
  end;

def only_editors:
  if (($editors | length) > 0) and has("customizations") and (.customizations | type) == "object"
  then .customizations |= with_entries(select(.key as $k | $editors | index([$k]) != null))
  else . end;

. as $all
| ($all[-1]) as $target
| ($all[:-1] | map(only_editors)) as $patches
| (reduce $patches[] as $p (null; if . == null then $p else dm(true; []; .; $p) end) // {})
| dm(false; []; .; $target)
