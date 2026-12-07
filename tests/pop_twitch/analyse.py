# usage: python3 -I analyse.py file  -- per villager, during walking steps: yaw step stats, reversals, speed jitter, pos-vs-velocity mismatch
import sys, math, collections
rows = collections.defaultdict(list)
for l in open(sys.argv[1]):
    f = l.split()
    if len(f) < 13: continue
    rows[f[1]].append(dict(t=float(f[0]), x=float(f[2]), y=float(f[3]), z=float(f[4]), yaw=float(f[5]), ty=float(f[6]),
        vx=float(f[7]), vy=float(f[8]), vz=float(f[9]), an=f[10], act=f[11], dt=float(f[12])))
def wrap(a): return (a + math.pi) % (2 * math.pi) - math.pi
for v, r in rows.items():
    n = 0; yawsteps = []; rev = 0; spd = []; mism = []; lastd = 0; anim_sw = 0; tsw = 0
    for a, b in zip(r, r[1:]):
        if a['an'] != b['an']:
            anim_sw += 1
            if '-q' not in sys.argv: print(f"  {v} t={b['t']:.2f} anim {a['an']}->{b['an']} act {a['act']}->{b['act']}")
        if b['an'] not in ('walk', 'run') : continue
        n += 1
        d = wrap(b['yaw'] - a['yaw'])
        if abs(d) > 0.02:
            yawsteps.append(d)
            if lastd * d < 0 and min(abs(d), abs(lastd)) > 0.15: rev += 1; print(f"  {v} t={b['t']:.2f} YAW REVERSAL {lastd:+.3f} -> {d:+.3f} (act {b['act']})")
            lastd = d
        if abs(b['ty'] - a['ty']) > 0.02 and abs(wrap(b['ty'] - a['ty'])) > 0.02: tsw += 1
        hs = math.hypot(b['vx'], b['vz']); spd.append(hs)
        mv = math.hypot(b['x'] - a['x'], b['z'] - a['z']) / max(b['dt'], 1e-3)
        mism.append(mv - hs)
    if n:
        m = sum(spd) / len(spd); sd = math.sqrt(sum((s - m) ** 2 for s in spd) / len(spd))
        mm = sum(abs(x) for x in mism) / len(mism)
        print(f"{v}: walk steps {n}, yaw changes {len(yawsteps)}, reversals(>0.15 rad both ways) {rev}, target-yaw changes {tsw}, anim switches {anim_sw}, speed mean {m:.2f} sd {sd:.2f} (min {min(spd):.2f} max {max(spd):.2f}), |moved/dt - v| mean {mm:.2f}")
