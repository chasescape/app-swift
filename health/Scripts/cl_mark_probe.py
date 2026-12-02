#!/usr/bin/env python3
"""探针：好评 CL_MARK（action/config get v2 / v3），与 App 网关加密一致。"""

from __future__ import annotations

import base64
import hashlib
import json
import ssl
import sys
import time
import uuid
import urllib.error
import urllib.request
from urllib.parse import quote

from Crypto.Cipher import AES
from Crypto.Util.Padding import pad, unpad

KEY_STR = "2IDPYCQAUECNCCC4"
BASE = "https://iostesthuyitool.jidiandian.cn"
PRD = "171491"
DEVICE = "c9a65770b6124f95924f6827c98ecab9"
PKG = "com.enlist.test.deficie"


def lb_decrypt(s: str) -> str:
    c = AES.new(KEY_STR.encode(), AES.MODE_CBC, KEY_STR.encode())
    return unpad(c.decrypt(base64.b64decode(s)), 16).decode()


BIZ_KEY = lb_decrypt("ZYgTosaSvRLJHl/ijIKuML1brxSCTeUjJGm9GGZKsOU=")
BIZ_IV = lb_decrypt("kcxihw2kO6Jw7IM/jzFIjW/FqzxPGuVQ+wuu7Q3L8mM=")
AUTH_KEY = lb_decrypt("vupH5pdFuhpKEemLeGG+Mh/VmvlvTiJNM0D/CvLm7Xs=")


def md5_url(s: str) -> str:
    forbidden = "!*'\"();:@&=+$,/?%#[]% "
    out: list[str] = []
    for ch in s:
        if ch in forbidden:
            out.append("%" + format(ord(ch), "02X"))
        elif ord(ch) < 128 and (ch.isalnum() or ch in "-_.~"):
            out.append(ch)
        else:
            out.append(quote(ch))
    return hashlib.md5("".join(out).encode()).hexdigest()


def enc_obj(obj: dict) -> str:
    raw = json.dumps(obj, ensure_ascii=False, separators=(",", ":"))
    c = AES.new(BIZ_KEY.encode(), AES.MODE_CBC, BIZ_IV.encode())
    return base64.b64encode(c.encrypt(pad(raw.encode("utf-8"), 16))).decode()


def dec_biz(b64: str) -> str:
    c = AES.new(BIZ_KEY.encode(), AES.MODE_CBC, BIZ_IV.encode())
    return unpad(c.decrypt(base64.b64decode(b64)), 16).decode()


def outer_sig(data_b64: str, ts: str, uid: str) -> str:
    raw = f"deviceId={DEVICE}&prdId={PRD}&timestamp={ts}&uuid={uid}&ver=1&data={data_b64}"
    c = AES.new(BIZ_KEY.encode(), AES.MODE_CBC, BIZ_IV.encode())
    return hashlib.md5(c.encrypt(pad(raw.encode(), 16))).hexdigest()


def tool_auth(ts: str, uid: str, path: str) -> str:
    inner_sig_raw = f"prdId={PRD}&deviceId={DEVICE}&timestamp={ts}&key={AUTH_KEY}"
    inner = {
        "prdId": PRD,
        "deviceId": DEVICE,
        "version": "1.0.0",
        "sysVersion": "26.6.2",
        "phoneType": "iPhone12,1",
        "brand": "iPhone",
        "qaid": "",
        "activityChannel": "61",
        "currentChannel": "61",
        "startFrom": "index",
        "appVersionCode": "100",
        "versionCode": "100",
        "platform": "ios",
        "service": uid,
        "timestamp": ts,
        "appVersion": "1.0.0",
        "packageName": PKG,
        "unimportantId": "",
        "requestPath": path,
        "signature": md5_url(inner_sig_raw),
    }
    s = json.dumps(inner, ensure_ascii=False, separators=(",", ":"))
    c = AES.new(AUTH_KEY.encode(), AES.MODE_CBC, AUTH_KEY.encode())
    return base64.b64encode(c.encrypt(pad(s.encode("utf-8"), 16))).decode()


def post_action_config(path: str, service_code: str = "CL_MARK") -> dict:
    business = {"serviceCode": service_code}
    data_b64 = enc_obj(business)
    ts = str(int(time.time() * 1000))
    uid = uuid.uuid4().hex
    body = {
        "data": data_b64,
        "signature": outer_sig(data_b64, ts, uid),
        "timestamp": ts,
        "uuid": uid,
        "ver": "1",
    }
    headers = {
        "Content-Type": "application/json",
        "type": "ios",
        "Tool-Auth-HelaGuadSDKHelper": tool_auth(ts, uid, path),
    }
    req = urllib.request.Request(
        BASE + path,
        data=json.dumps(body).encode(),
        method="POST",
        headers=headers,
    )
    try:
        with urllib.request.urlopen(req, timeout=60, context=ssl.create_default_context()) as resp:
            raw = resp.read().decode()
            status = resp.status
    except urllib.error.HTTPError as err:
        raw = err.read().decode()
        status = err.code
    payload = json.loads(raw) if raw else {}
    payload["_http_status"] = status
    if payload.get("code") == 0 and isinstance(payload.get("data"), str) and payload["data"]:
        try:
            plain = dec_biz(payload["data"])
            payload["data_decrypted"] = plain
            if plain.startswith("{"):
                payload["data_json"] = json.loads(plain)
        except Exception as exc:  # noqa: BLE001
            payload["decrypt_error"] = str(exc)
    return payload


def main() -> None:
    paths = sys.argv[1:] or [
        "/tool-appbase-service/api/action/config/get/v2",
        "/tool-appbase-service/api/action/config/get/v3",
    ]
    for path in paths:
        print("=" * 60)
        print(path)
        result = post_action_config(path)
        print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
