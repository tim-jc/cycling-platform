import runpy
import unittest

m = runpy.run_path("scripts/audits/build_gps_incremental_utility.py")


class UtilityEvidenceTest(unittest.TestCase):
    def test_full_support_required(self):
        f = m["nested"]
        self.assertTrue(f({"support_ids":"11 12 13"}, {11,12,13,14}))
        self.assertFalse(f({"support_ids":"10 11 12 13"}, {11,12,13,14}))
        self.assertFalse(f({"support_ids":""}, {11,12,13,14}))

    def test_fit_ordinal_overlap_is_not_a_downstream_match(self):
        pair = dict(case="kingston",pair_from="1",pair_to="2",
                    spatiotemporal_row="",distance_row="",speed_row="")
        w = dict(representation="ORIGINAL_FIT",**{"from":"1","to":"2"})
        with self.assertRaisesRegex(ValueError,"Unmatched downstream"):
            m["compare"]("kingston",((1,2),(),("w",),()),[],[pair],{},{"w":w})
        packet = m["compare"]("kingston",((1,2),(),(),("w",)),[],[pair],{},{"w":w})
        self.assertEqual(packet["matched_temporal"],[])
        self.assertEqual(packet["separate_fit_context"],[w])


if __name__=="__main__":
    unittest.main()
