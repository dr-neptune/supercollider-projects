"""Original motion-driven bead cloud and unresolved-grain rattle excitation.

This is a physically informed1D approximation, not a calibrated rigid-body
simulation. Independent beads collide with two moving endcaps; a decaying
reservoir approximates unresolved small rattles. No STK source is copied.
"""
import numpy as np


def simulate(strokes,accents,duration,*,seed=805132,strength=1.0,
             particles=40,half_width=.022,travel=.016,drag=4.5,
             restitution=.34,memory_seconds=.070,physics_rate=2000):
    strokes=np.asarray(strokes,dtype=float)
    accents=np.asarray(accents,dtype=float)
    if len(strokes)!=len(accents) or len(strokes)<2 or np.any(np.diff(strokes)<=0):
        raise ValueError('Need at least2 ordered stroke times and matching accents')
    if duration<=strokes[-1] or particles<1 or half_width<=0 or strength<0:
        raise ValueError('Invalid physical duration, geometry or strength')
    rng=np.random.default_rng(seed)
    dt=1/physics_rate
    times=np.arange(round(duration*physics_rate))/physics_rate
    # A24ms hand lead allows grain travel around the established pulse.
    reversals=strokes-.024
    final=reversals[-1]+np.median(np.diff(strokes))
    points=np.r_[reversals,final]
    strength_at=np.r_[accents,accents[-1]]
    endpoints=travel*strength*((-1.)**np.arange(len(points)))*(.72+.28*np.sqrt(strength_at))
    accel=np.zeros(len(times))
    phase_index=np.searchsorted(points,times,side='right')-1
    moving=(phase_index>=0)&(phase_index<len(points)-1)
    j=phase_index[moving]
    width=points[j+1]-points[j]
    u=(times[moving]-points[j])/width
    accel[moving]=(endpoints[j+1]-endpoints[j])*.5*(np.pi/width)**2*np.cos(np.pi*u)
    radius=rng.uniform(.0003,.0006,particles)
    limits=half_width-radius
    q=rng.uniform(-.82,.82,particles)*limits
    velocity=np.zeros(particles)
    mass=rng.uniform(.7,1.3,particles)
    damping=drag*rng.uniform(.72,1.30,particles)
    bounce=restitution*rng.uniform(.75,1.25,particles)
    collisions=[]
    energy=np.zeros(len(times))
    slide=np.zeros(len(times))
    mean_velocity=np.zeros(len(times))
    reservoir=0.
    decay=np.exp(-dt/memory_seconds)
    max_position=0.
    for k,t in enumerate(times):
        velocity+=(-accel[k]-damping*velocity)*dt
        q+=velocity*dt
        wall=np.abs(q)>limits
        if wall.any():
            indexes=np.flatnonzero(wall)
            for bead in indexes:
                side=1 if q[bead]>0 else -1
                speed=abs(velocity[bead])
                # Quiet contact sticks until the next reversal pulls it away.
                if speed>.018:
                    impulse=float(mass[bead]*speed**1.18)
                    collisions.append(dict(time=float(t),side=side,bead=int(bead),
                        speed=float(speed),impulse=impulse))
                    reservoir+=mass[bead]*speed*speed/particles
                    q[bead]=side*max(0,2*limits[bead]-abs(q[bead]))
                    velocity[bead]=-side*speed*bounce[bead]*rng.uniform(.90,1.10)
                else:
                    q[bead]=side*limits[bead]
                    velocity[bead]=0
        q=np.clip(q,-limits,limits)
        reservoir*=decay
        energy[k]=reservoir
        near=np.clip((np.abs(q)/limits-.65)/.35,0,1)
        slide[k]=float(np.mean(np.abs(velocity)*near))
        mean_velocity[k]=float(np.mean(np.abs(velocity)))
        max_position=max(max_position,float(np.max(np.abs(q))))
    return dict(time=times,energy=energy,slide=slide,mean_velocity=mean_velocity,
        collisions=collisions,max_position=max_position,half_width=half_width,
        hand_acceleration=accel,last_motion_end=float(final),
        parameters=dict(seed=seed,particles=particles,half_width=half_width,travel=travel,
            drag=drag,restitution=restitution,memory_seconds=memory_seconds,physics_rate=physics_rate,
            hand_anticipation_seconds=.024,strength=strength))


def excitation(motion,seconds,*,sample_rate=48000,seed=805133,
               scatter_seconds=.018,contacts_per_catch=7,reservoir_gain=.55):
    rng=np.random.default_rng(seed)
    count=round(seconds*sample_rate)
    sound=np.zeros((count,4),dtype=float)
    for e in motion['collisions']:
        # Resolved endcap impact excites a small, energy-normalized cloud of
        # unresolved bead contacts. A quieter first touch precedes the catch.
        if scatter_seconds:
            delays=np.r_[0,np.minimum(rng.gamma(1.5,scatter_seconds,contacts_per_catch-1),.090)]
            weights=np.exp(-delays/.055)
            weights[0]=.35
            weights/=np.sqrt(np.sum(weights*weights))
        else:delays,weights=np.array([0.]),np.array([1.])
        for delay,weight in zip(delays,weights):
            at=round((e['time']+delay)*sample_rate)
            if at>=count:continue
            n=min(round(rng.uniform(.0012,.0038)*sample_rate),count-at)
            u=np.linspace(0,1,n)
            grain=rng.standard_normal(n)*np.sin(np.pi*u)*np.exp(-2.4*u)
            sound[at:at+n,0 if e['side']<0 else 1]+=grain*e['impulse']*weight
    energy=np.interp(np.arange(count)/sample_rate,motion['time'],motion['energy'],right=0)
    slide=np.interp(np.arange(count)/sample_rate,motion['time'],motion['slide'],right=0)
    # A persistent reservoir adds diffuse micro-contacts after resolved catches.
    sound[:,2]=rng.standard_normal(count)*(np.sqrt(energy)*reservoir_gain+slide*.10)
    sound[:,3]=np.sqrt(energy)
    peak=float(np.max(abs(sound[:,:3])))
    if peak:sound[:,:3]*=.6/peak
    assert np.isfinite(sound).all()
    return sound
