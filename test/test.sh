#!/usr/bin/env bats

setup () {
  name="psortem"
  bats_require_minimum_version 1.5.0
  dir=$(dirname "$BATS_TEST_FILENAME")
  cd "$dir"
  exe="$dir/../$name"
}

@test "Script syntax check" {
  run -0 perl -c "$exe"
}
@test "Version" {
  run -0 $exe -v
  [[ "$output" =~ "$name " ]]
}
@test "Help" {
  run -0 $exe -h
  [[ "$output" =~ "merge" ]]
}
@test "Citation" {
  run -0 $exe -C
  [[ "$output" =~ "Seemann" ]]
}
@test "No parameters" {
  run ! $exe
}
@test "Bad option" {
  run ! $exe -Q
}
@test "Bad -k" {
  run ! $exe -k 0
  [[ "$output" =~ "ERROR:" ]]
}
@test "Plain files" {
  run -0 $exe -q -n N01.txt N01.txt
  [[ "${lines[-2]}" =~ "100" ]]
}
@test "Compressed & unsorted files" {
  run -0 $exe -q -s N0*
  [[ "${lines[-1]}" =~ "9995" ]]
}
@test "Quiet mode still prints errors" {
  run ! $exe -q -k 0
  [[ "$output" =~ "ERROR:" ]]
}
@test "Custom temp dir (-T)" {
  td=$(mktemp -d)
  run -0 $exe -T "$td" -n N01.txt N01.txt
  rmdir "$td"
  [[ "$output" =~ "Working in: $td" ]]
}
@test "Output file (-o) plain and compressed" {
  td=$(mktemp -d)
  run -0 $exe -q -n -o "$td/out.txt" N01.txt N01.txt
  [[ "$(tail -n 1 "$td/out.txt")" == "100" ]]
  run -0 $exe -q -n -o "$td/out.bz2" N01.txt N01.txt
  [[ "$(bzip2 -dc "$td/out.bz2" | tail -n 1)" == "100" ]]
  rm -rf "$td"
}
@test "Sort options with dollar sign (-S)" {
  run -0 $exe -q -S "-k1,1n -t\$'\t'" N01.txt N01.txt
  [[ "${lines[-1]}" == "100" ]]
}
@test "FOFN with blank lines (-f)" {
  fofn=$(mktemp)
  printf "N01.txt\n\nN01.txt\n\n" > "$fofn"
  run -0 $exe -q -n -f "$fofn"
  rm -f "$fofn"
  [[ "${lines[-1]}" == "100" ]]
}
@test "Filenames with spaces" {
  td=$(mktemp -d)
  cp N01.txt "$td/file one.txt"
  cp N01.txt "$td/file two.txt"
  run -0 $exe -q -n -o "$td/out file.txt" "$td/file one.txt" "$td/file two.txt"
  [[ "$(tail -n 1 "$td/out file.txt")" == "100" ]]
  rm -rf "$td"
}
