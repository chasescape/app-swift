#!/usr/bin/env python3
"""本地探针：赛博 chatNotStream/enc（与 HelaGuad 网关加密一致）。用法：python3 Scripts/saibo_chat_probe.py [theme]"""

from __future__ import annotations

import base64
import hashlib
import json
import ssl
import sys
import time
import uuid
import urllib.request
from urllib.parse import quote

from Crypto.Cipher import AES
from Crypto.Util.Padding import pad, unpad

KEY_STR = "2IDPYCQAUECNCCC4"
PATH = "/tool-chat-service/api/saibo/ai/chatNotStream/enc"
BASE = "https://iostesthuyitool.jidiandian.cn"
PRD = "171491"
DEVICE = "c9a65770b6124f95924f6827c98ecab9"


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


def tool_auth(ts: str, uid: str) -> str:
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
        "packageName": "com.enlist.test.deficie",
        "unimportantId": "",
        "requestPath": PATH,
        "signature": md5_url(inner_sig_raw),
    }
    s = json.dumps(inner, ensure_ascii=False, separators=(",", ":"))
    c = AES.new(AUTH_KEY.encode(), AES.MODE_CBC, AUTH_KEY.encode())
    return base64.b64encode(c.encrypt(pad(s.encode("utf-8"), 16))).decode()


def post(theme: str) -> dict:
    extra = HGSaibo_demo_extra()
    session_id = PRD + DEVICE + uuid.uuid4().hex
    if len(session_id) < 32:
        session_id += uuid.uuid4().hex
    session_id = session_id[:64]

    business = {
        "appName": "健康守护官",
        "enableCitation": False,
        "enableSystemMemory": False,
        "enableWebSearch": False,
        "extraParams": extra,
        "multiChat": False,
        "prdId": PRD,
        "saveChatHistory": False,
        "sessionId": session_id,
        "theme": theme,
        "userImgs": [],
    }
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
        "Tool-Auth-HelaGuadSDKHelper": tool_auth(ts, uid),
    }
    req = urllib.request.Request(
        BASE + PATH,
        data=json.dumps(body).encode(),
        method="POST",
        headers=headers,
    )
    with urllib.request.urlopen(req, timeout=180, context=ssl.create_default_context()) as resp:
        payload = json.loads(resp.read().decode())
    if payload.get("code") == 0 and payload.get("ciphertext") and isinstance(payload.get("data"), str):
        payload["data_decrypted"] = dec_biz(payload["data"])
    return payload


def HGSaibo_demo_extra() -> dict:
    keys = [
        "times",
        "HR_BPM", "IHB_COUNT", "BR_BPM", "BP_SYSTOLIC", "BP_DIASTOLIC", "HRV_SDNN",
        "BP_RPP", "BP_TAU", "VITALITY", "MSI", "SLEEP_QUALITY", "ANXIETY_INDEX",
        "BMI_CALC", "AGE", "AGE_CVM", "WAIST_TO_HEIGHT", "ABSI", "HEIGHT", "WEIGHT",
        "WAIST_CIRCUM", "BP_CVD", "CVD_MULTI_YEAR_RISK_YEARS", "CVD_MULTI_YEAR_RISK_PROBS",
        "BP_HEART_ATTACK", "BP_STROKE", "HPT_RISK_PROB", "DBT_RISK_PROB", "HDLTC_RISK_PROB",
        "TG_RISK_PROB", "FLD_RISK_PROB", "OVERALL_METABOLIC_RISK_PROB", "HBA1C_RISK_PROB",
        "MFBG_RISK_PROB", "HEALTH_SCORE", "MENTAL_SCORE", "PHYSICAL_SCORE", "PHYSIO_SCORE",
        "RISKS_SCORE", "VITAL_SCORE",
    ]
    values = {
        "times": "1",
        "HR_BPM": "72",
        "IHB_COUNT": "0",
        "BR_BPM": "16.0",
        "BP_SYSTOLIC": "120",
        "BP_DIASTOLIC": "80",
        "HRV_SDNN": "45.0",
        "BP_RPP": "3.95",
        "BP_TAU": "1.20",
        "VITALITY": "4.2",
        "MSI": "3.8",
        "SLEEP_QUALITY": "4.0",
        "ANXIETY_INDEX": "2.5",
        "BMI_CALC": "22.5",
        "AGE": "30",
        "AGE_CVM": "32",
        "WAIST_TO_HEIGHT": "0.50",
        "ABSI": "0.08",
        "HEIGHT": "170",
        "WEIGHT": "65.0",
        "WAIST_CIRCUM": "85.0",
        "BP_CVD": "12.5",
        "CVD_MULTI_YEAR_RISK_YEARS": "10.0",
        "CVD_MULTI_YEAR_RISK_PROBS": "15.0",
        "BP_HEART_ATTACK": "8.0",
        "BP_STROKE": "6.0",
        "HPT_RISK_PROB": "20.0",
        "DBT_RISK_PROB": "10.0",
        "HDLTC_RISK_PROB": "15.0",
        "TG_RISK_PROB": "12.0",
        "FLD_RISK_PROB": "18.0",
        "OVERALL_METABOLIC_RISK_PROB": "22.0",
        "HBA1C_RISK_PROB": "11.0",
        "MFBG_RISK_PROB": "13.0",
        "HEALTH_SCORE": "85",
        "MENTAL_SCORE": "4.2",
        "PHYSICAL_SCORE": "4.0",
        "PHYSIO_SCORE": "4.1",
        "RISKS_SCORE": "3.5",
        "VITAL_SCORE": "4.3",
    }
    return {k: values[k] for k in keys}


def main() -> None:
    theme = sys.argv[1] if len(sys.argv) > 1 else "Health_Scanner"
    result = post(theme)
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
