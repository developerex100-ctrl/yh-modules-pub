#!/usr/bin/env python3
"""Terjemahkan seluruh app text (en.json) ke Bahasa Indonesia lewat endpoint publik Google Translate."""
import json, os, re, sys, time, urllib.parse, urllib.request

SRC = '/tmp/en.json'
OUT = '/tmp/id.json'
CACHE = '/tmp/id_cache.json'
PH = re.compile(r'(:[A-Za-z_][A-Za-z0-9_]*|\{[^{}]+\}|%[sd]|%\([A-Za-z_]+\)s)')

cache = {}
if os.path.exists(CACHE):
    try:
        cache = json.load(open(CACHE))
    except Exception:
        cache = {}

def protect(text):
    tokens = []
    def rep(m):
        tokens.append(m.group(0))
        return '@@P%d@@' % (len(tokens) - 1)
    return PH.sub(rep, text), tokens

def restore(text, tokens):
    for i, t in enumerate(tokens):
        text = text.replace('@@P%d@@' % i, t).replace('@@ P%d @@' % i, t).replace('@@P%d @@' % i, t).replace('@@ P%d@@' % i, t)
    return text

def translate(text):
    if text in cache:
        return cache[text]
    if not re.search(r'[A-Za-z]', text):
        return text
    q, tokens = protect(text)
    url = 'https://translate.googleapis.com/translate_a/single?' + urllib.parse.urlencode(
        {'client': 'gtx', 'sl': 'en', 'tl': 'id', 'dt': 't', 'q': q})
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
    for attempt in range(3):
        try:
            with urllib.request.urlopen(req, timeout=20) as r:
                data = json.loads(r.read().decode('utf-8'))
            out = ''.join(seg[0] for seg in data[0] if seg and seg[0])
            out = restore(out, tokens)
            cache[text] = out
            return out
        except Exception:
            time.sleep(1 + attempt * 2)
    return text

def main():
    src = json.load(open(SRC, encoding='utf-8'))
    keys = list(src.keys())
    total = len(keys)
    print('total teks: %d' % total)
    done = 0
    for i, k in enumerate(keys, 1):
        v = src[k]
        if not isinstance(v, str) or not v.strip():
            continue
        src[k] = translate(v)
        done += 1
        if done % 50 == 0:
            json.dump(cache, open(CACHE, 'w'), ensure_ascii=False)
            print('  %d/%d' % (i, total), flush=True)
        time.sleep(0.05)
    json.dump(cache, open(CACHE, 'w'), ensure_ascii=False)
    json.dump(src, open(OUT, 'w', encoding='utf-8'), ensure_ascii=False, indent=4)
    print('selesai: %s (%d teks)' % (OUT, total))

main()
