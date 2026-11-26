import runpy
import unittest

m = runpy.run_path("scripts/audits/build_gps_diagnostic_interactions.py")


class InteractionTest(unittest.TestCase):
    def test_reviewed_region_respects_full_support(self):
        f = m["support_region"]
        self.assertEqual(f("cannon", [86, 87, 88]), "CROSSES_REVIEWED_BOUNDARY")
        self.assertEqual(f("cannon", [87, 88]), "WITHIN_DISPLACED_CONTEXT")
        self.assertEqual(f("cannon", [109, 110]), "FOLLOWING_CONTEXT")

    def test_extra_support_and_missing_family_are_retained(self):
        row = dict(d2_case="control", from_sample_index="10", to_sample_index="11",
                   diagnostic_family="C_SPEED", evidence_id="B:1", support_ids="9 10 11",
                   native_support_grain="TRIPLET", evidence_state="UNINFORMATIVE")
        result, = m["pair_rows"]([row])
        self.assertEqual(result["speed_support"], "9 10 11")
        self.assertEqual(result["distance_state"], "NOT_PRESENT")
        with self.assertRaises(ValueError):
            m["pair_rows"]([row,row])
        with self.assertRaises(ValueError):
            m["pair_rows"]([dict(row, diagnostic_family="A_SPATIOTEMPORAL")])


if __name__=="__main__":
    unittest.main()
