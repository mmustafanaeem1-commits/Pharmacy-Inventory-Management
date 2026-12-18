"""Raast P2P QR payload (State Bank of Pakistan P2P QR format, tag 00 = '02').

The customer scans the QR in JazzCash / Easypaisa / any bank app: the receiver's IBAN and the exact
bill amount are already filled in, so nothing has to be typed. No network calls, nothing is stored.
"""
from datetime import datetime, timedelta
from decimal import Decimal, ROUND_HALF_UP


def _field(tag, value):
    if len(value) > 99:
        raise ValueError(f"QR field {tag} is too long")
    return f"{tag}{len(value):02d}{value}"


def crc16(text):
    """CRC-16/CCITT-FALSE (poly 0x1021, init 0xFFFF) as 4 uppercase hex digits, as EMVCo requires."""
    crc = 0xFFFF
    for byte in text.encode("utf-8"):
        crc ^= byte << 8
        for _ in range(8):
            crc = ((crc << 1) ^ 0x1021) & 0xFFFF if crc & 0x8000 else (crc << 1) & 0xFFFF
    return f"{crc:04X}"


def normalize_iban(iban):
    iban = "".join(str(iban or "").split()).upper()
    if len(iban) != 24 or not iban.startswith("PK") or not iban.isalnum():
        raise ValueError("Invalid Pakistani IBAN (must be 24 characters starting with PK).")
    rearranged = iban[4:] + iban[:4]
    if int("".join(str(int(c, 36)) for c in rearranged)) % 97 != 1:
        raise ValueError("IBAN checksum is wrong. Please re-check the IBAN in config.py.")
    return iban


def amount_text(amount):
    amt = Decimal(str(amount)).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    if amt <= 0 or len(f"{amt:f}") > 13:
        raise ValueError("Amount must be greater than zero.")
    return f"{amt:.0f}" if amt == amt.to_integral_value() else f"{amt:.2f}"


def raast_p2p_payload(iban, amount, expires_at, particulars=None, bank_name=None):
    """Dynamic QR (amount fixed). `expires_at` is a naive local datetime: apps reject amount QRs without an expiry."""
    out = _field("00", "02") + _field("01", "12") + _field("02", "00")
    if bank_name:
        out += _field("03", bank_name[:25])
    out += _field("04", normalize_iban(iban)) + _field("05", amount_text(amount))
    if particulars:
        out += _field("06", particulars[:30])
    out += _field("07", expires_at.strftime("%d%m%Y%H%M"))
    out += "1004"
    return out + crc16(out)
