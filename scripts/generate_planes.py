#!/usr/bin/env python3
"""Planes-style leansphincs bytecode generator (PR883-matched)."""
badAdrs=0xffffffff00000000ffffffffffffffff
low=(1<<112)-1
top=((1<<256)-1)-low

def build(planes=True):
    b=[]
    def op(*s): b.extend(s)
    def push(n):
        v=int(n)&((1<<256)-1)
        if v==0:
            op(0x5f); return
        a=[]
        while v:
            a.insert(0,v&255); v>>=8
        op(0x5f+len(a),*a)
    def load(i):
        push(4+32*i); op(0x35)
    def store(i):
        push(i); op(0x52)
    def hash_(n):
        push(n); op(0x5f); op(0x20)
    push(644); op(0x36,0x10)
    op(0x5f); op(0x35); push(224); op(0x1c); push(0x1b2cacbb); op(0x18,0x17)
    op(0x34,0x17)
    load(1); push(badAdrs); op(0x16,0x17)
    load(3); push(32); op(0x1c,0x17)
    load(0); load(2); op(0x17)
    for i in range(4,20):
        load(i); op(0x17)
    push(low); op(0x16,0x17)
    fix=len(b); op(0x61,0,0,0x57)
    load(1)
    load(0); op(0x80); store(0); store(160)
    op(0x80); push(7<<96); op(0x17); store(18)
    load(2); store(50); load(3); push(224); op(0x1b); store(68)
    hash_(72); push(224); op(0x1c)
    for g in [8,4,2,1]:
        mask=0
        for i in range(0,16,g):
            mask |= ((1<<(g*2))-1)<<(i*8)
        push(1+(1<<(6*g))); op(0x02)
        push(mask); op(0x16)
    push(((1<<128)-1)//255); op(0x81,0x02); push(16); op(0x1a); push(24); op(0x14); store(544)
    if planes:
        rep=((1<<128)-1)//255
        op(0x80); push(6); op(0x1b); push(rep*64); op(0x16); push(rep*50); op(0x17,0x90)
        push(5); op(0x1b); push(rep*64); op(0x16); push(rep*50); op(0x17)
        op(0x81,0x81,0x17,0x82,0x82,0x16,0x92,0x50)
    for i in range(16):
        load(4+i); store(50)
        op(0x83)
        if i: push(i<<32); op(0x17)
        store(18)
        for s in range(3):
            if s: push(s); push(49); op(0x53)
            hash_(68)
            op([0x81,0x82,0x83][s]); push(16+i); op(0x1a,0x52)
        push(50); op(0x51); store(210+18*i)
    op(0x83)
    push(1<<96); op(0x17); store(178)
    push(338); push(160); op(0x20); push(top); op(0x16); store(512)
    push(64); push(512); op(0xf3)
    b[fix+1]=(len(b)>>8)&255
    b[fix+2]=len(b)&255
    op(0x5b,0x5f,0x5f,0xfd)
    return bytes(b)

if __name__=="__main__":
    bc=build()
    print("0x"+bc.hex())
    print("len", len(bc), file=__import__("sys").stderr)
