#!/bin/sh
# nson-check.sh — local check for NsonEngine.
# Compiles the engine, runs a scripted session (C++ class, C++ project,
# Python script, HTML page, history), verifies the generated files, and
# builds + runs the generated C++ project and Python script.
# Run from the repo root: sh scripts/nson-check.sh
set -e
cd "$(dirname "$0")/.."

CXX="${CXX:-g++}"
echo "== compile =="
"$CXX" -std=c++17 -Wall -Wextra -o /tmp/nson_check "Nsonengine1 2 3 AI.cpp"
echo "compile OK"

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT
cp /tmp/nson_check "$WORKDIR/nson"
cd "$WORKDIR"

echo "== run scripted session =="
printf '5\n6\n1\nTestClass\n2\nTestProj\n3\ntestscript\n4\ntestpage\n6\n0\n' | ./nson > run.log 2>&1
echo "run exit 0"

check() {
  if ! grep -q "$1" run.log; then
    echo "FAIL: output missing: $1"
    exit 1
  fi
}
check "NSON ENGINE"
check "C++ class generated successfully"
check "C++ project generated successfully"
check "Python file generated successfully"
check "HTML page generated successfully"
check "NsonEngine shutting down"
echo "output checks OK"

for f in NsonOutput/TestClass/TestClass.h NsonOutput/TestClass/TestClass.cpp NsonOutput/TestProj/main.cpp NsonOutput/TestProj/CMakeLists.txt NsonOutput/TestProj/README.md NsonOutput/testscript.py NsonOutput/testpage.html; do
  [ -f "$f" ] || { echo "FAIL: missing generated file $f"; exit 1; }
done
grep -q "Hello from NsonEngine" NsonOutput/testpage.html || { echo "FAIL: greeting missing from generated page"; exit 1; }
echo "generated-file checks OK"

echo "== generated C++ project builds and runs =="
cmake -S NsonOutput/TestProj -B NsonOutput/TestProj/build > /dev/null 2>&1
cmake --build NsonOutput/TestProj/build > /dev/null 2>&1
NsonOutput/TestProj/build/TestProj | grep -q "Hello from NsonEngine generated code!" || { echo "FAIL: generated project output wrong"; exit 1; }
echo "generated project OK"

echo "== generated Python script runs =="
python3 NsonOutput/testscript.py | grep -q "Hello from NsonEngine generated code!" || { echo "FAIL: generated script output wrong"; exit 1; }
echo "generated script OK"

echo "== Nson character chat checks =="
printf '7\nmy name is Saul\nremember Saul prefers C++ projects\nremember the test fact about templates\nwhat is my name\nwhat do you remember\nwhat time is it\nwho are you\nwhat is foxmail\npython is the best language\nwhat is the capital of Zorblax\nwhat is the weather today\ngenerate cpp class ChatClass\ngenerate python chatscript\nlist templates\nshow history\nstatus\nforget test fact about templates\nwhat do you remember\nexit\n0\n' | ./nson > chat.log 2>&1
chatcheck() {
  if ! grep -q "$1" chat.log; then
    echo "FAIL: chat output missing: $1"
    exit 1
  fi
}
chatcheck "Talking with Nson"
chatcheck "Nice to meet you, Saul"
chatcheck "Your name is Saul"
chatcheck "Saul prefers C++ projects"
chatcheck "The current local time is"
chatcheck "I am Nson, the AI character of NsonEngine"
chatcheck "FoxMail is Saul's real"
chatcheck "I disagree"
chatcheck "I do not know that yet. I will not guess."
chatcheck "cannot fetch live weather"
chatcheck "C++ class generated successfully"
chatcheck "Done — 'ChatClass' is generated"
chatcheck "Python file generated successfully"
chatcheck "TEMPLATE LIBRARY"
chatcheck "GENERATION HISTORY"
chatcheck "5 templates available, 2 file(s) generated"
chatcheck "Forgot 1 memory"
chatcheck "Goodbye"
[ -f NsonOutput/ChatClass/ChatClass.h ] || { echo "FAIL: chat-generated class missing"; exit 1; }
[ -f NsonOutput/chatscript.py ] || { echo "FAIL: chat-generated script missing"; exit 1; }
grep -q "test fact about templates" nson_memory.txt && { echo "FAIL: forgotten memory still in nson_memory.txt"; exit 1; }
grep -q "Saul prefers C++ projects" nson_memory.txt || { echo "FAIL: kept memory missing from nson_memory.txt"; exit 1; }
echo "character chat checks OK (18 output checks, 2 chat-generated files, memory file verified)"

echo "== Nson character memory across runs =="
printf '7\nwhat is my name\nwhat do you remember\nexit\n0\n' | ./nson > chat2.log 2>&1
grep -q "Hello, Saul" chat2.log || { echo "FAIL: second run did not greet Saul by name"; exit 1; }
grep -q "Your name is Saul" chat2.log || { echo "FAIL: second run did not recall the name"; exit 1; }
grep -q "Saul prefers C++ projects" chat2.log || { echo "FAIL: second run did not recall the fact"; exit 1; }
echo "memory-across-runs checks OK (3 checks)"

echo "ALL CHECKS PASSED"
