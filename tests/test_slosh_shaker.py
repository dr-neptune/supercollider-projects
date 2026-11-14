"""Behavioral checks for the independent bead-motion algorithm (no audio server)."""
from pathlib import Path
import importlib.util
import unittest
import numpy as np

ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('slosh',ROOT/'tracks/haunted-two-step/sketches/slosh-shaker-model-v5.py')
model=importlib.util.module_from_spec(spec)
spec.loader.exec_module(model)


class MotionChecks(unittest.TestCase):
    def test_stationary_hand_does_not_inject_energy(self):
        a=model.simulate([.1,.25,.4,.55],[1,.35,.7,.4],.9,seed=42,strength=0)
        self.assertEqual(len(a['collisions']),0)
        self.assertEqual(float(np.max(a['energy'])),0)

    def test_seed_reproduces_motion_but_different_fill_changes_it(self):
        args=([.1,.25,.4,.55,.7],[1,.35,.7,.4,1],1.2)
        a=model.simulate(*args,seed=42)
        b=model.simulate(*args,seed=42)
        c=model.simulate(*args,seed=43)
        self.assertEqual(a['collisions'],b['collisions'])
        self.assertTrue(np.array_equal(a['energy'],b['energy']))
        self.assertNotEqual(a['collisions'],c['collisions'])
        self.assertGreater(len(a['collisions']),10)

    def test_beads_carry_motion_across_reversals_and_settle(self):
        a=model.simulate([.1,.25,.4,.55,.7,.85],[1,.35,.7,.4,1,.35],2.0,seed=7)
        self.assertTrue(np.isfinite(a['energy']).all())
        self.assertLessEqual(a['max_position'],a['half_width']+1e-9)
        energies=np.interp([.25,.4,.55,.7],a['time'],a['energy'])
        self.assertTrue(np.all(energies>0),energies)
        self.assertLess(np.max(a['energy'][-100:]),np.max(a['energy'])*.02)
        self.assertTrue(any(event['time']>.85 for event in a['collisions']))

    def test_excitation_is_quiet_at_rest_and_seeded(self):
        stopped=model.simulate([.1,.25,.4],[1,.35,.7],.8,seed=42,strength=0)
        self.assertEqual(float(np.max(abs(model.excitation(stopped,.8)))),0)
        moving=model.simulate([.1,.25,.4],[1,.35,.7],.8,seed=42)
        a=model.excitation(moving,.8,seed=14)
        b=model.excitation(moving,.8,seed=14)
        self.assertTrue(np.array_equal(a,b))
        self.assertEqual(a.shape,(38400,4))
        self.assertTrue(np.isfinite(a).all())

    def test_a_catch_spreads_into_a_cloud_of_smaller_contacts(self):
        movement=dict(time=np.array([0.,.4]),energy=np.zeros(2),slide=np.zeros(2),
            collisions=[dict(time=.1,side=1,bead=0,speed=1,impulse=1)])
        a=model.excitation(movement,.4,seed=11,scatter_seconds=0)
        b=model.excitation(movement,.4,seed=11,scatter_seconds=.018)
        def span(x):
            energy=np.sum(x[:,:2]**2,axis=1)
            c=np.cumsum(energy)/np.sum(energy)
            return (np.searchsorted(c,.9)-np.searchsorted(c,.1))/48000
        self.assertGreater(span(b),span(a)*4)


if __name__=='__main__':unittest.main()
