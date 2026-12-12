"""One-shot, read-only compatibility probe for the upstream Askey client."""
from __future__ import annotations

import argparse
import getpass
import ipaddress
import json
import math
import sys

from modem_vivo.client import VivoModemClient, _extract_var, _parse_optical_power


def collect(client: VivoModemClient) -> dict:
    client.login()
    status = client.get_page("index_cliente.asp")
    about = client.get_page("about-power-box.asp")
    stats = client.get_page("device-management-statistics.asp")

    def flag(name: str) -> bool | None:
        value = _extract_var(status, name)
        return {"0": False, "1": True}.get(value)

    raw_power = _extract_var(status, "opticalPower") or _extract_var(stats, "opticalPower")
    parsed = _parse_optical_power(raw_power)
    power = {
        key: value
        for key, value in parsed.items()
        if key in ("rx", "tx") and math.isfinite(value)
    }
    model = client._extract_table_value(about, "Modelo")
    gpon = flag("gponUp")
    gpon_status = _extract_var(status, "gponStatus") or _extract_var(stats, "gponSt")
    return {
        "model": model,
        "software_version": client._extract_table_value(about, "Software"),
        "hardware_version": client._extract_table_value(about, "Hardware"),
        "gpon_up": gpon,
        "gpon_status": gpon_status,
        "ppp_up": flag("pppStatus"),
        "optical_power_dbm": {"rx": power.get("rx"), "tx": power.get("tx")},
        "markers": {
            "model": model is not None,
            "gponUp": _extract_var(status, "gponUp") is not None,
            "gponStatus_or_gponSt": gpon_status is not None,
            "opticalPower": raw_power is not None,
            "gponSn": _extract_var(stats, "gponSn") is not None,
            "ethIntfSts": _extract_var(stats, "ethIntfSts") is not None,
            "wlanIntfSts": _extract_var(stats, "wlanIntfSts") is not None,
        },
        "gpon_probe_complete": bool(model and gpon is not None and "rx" in power and "tx" in power),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ip", required=True, type=ipaddress.IPv4Address)
    parser.add_argument("--usuario", default="admin")
    args = parser.parse_args()
    if not any(args.ip in ipaddress.IPv4Network(net) for net in (
        "10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"
    )):
        parser.error("Use a private RFC1918 modem management address.")
    if not sys.stdin.isatty():
        parser.error("Run interactively in a terminal; password input must not be piped.")
    senha = getpass.getpass("Senha local do modem: ")
    if not senha:
        parser.error("Empty password.")
    client = VivoModemClient(ip=str(args.ip), usuario=args.usuario, senha=senha)
    client.session.trust_env = False
    try:
        result = collect(client)
    except Exception as exc:
        # Never print raw HTTP bodies, URLs, cookies or exception messages.
        print(json.dumps({"error_type": type(exc).__name__, "gpon_probe_complete": False}))
        return 1
    finally:
        client.session.close()
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0 if result["gpon_probe_complete"] else 2


if __name__ == "__main__":
    raise SystemExit(main())
