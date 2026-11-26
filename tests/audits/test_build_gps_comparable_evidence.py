import runpy
import unittest

m = runpy.run_path("scripts/audits/build_gps_comparable_evidence.py")


class ComparableEvidenceTest(unittest.TestCase):
    def setUp(self):
        self.obs = [{"sample_index": str(i)} for i in (10, 11, 12, 13, 14)]

    def test_native_support_is_not_association(self):
        row = dict(diagnostic_name="implied_movement_plausibility", grain="SEGMENT",
                   from_sample_index="11", to_sample_index="12",
                   measured_characteristics="speed_change_mps=2")
        self.assertEqual(m["source_support"](row, self.obs),
                         ("TRIPLET", [10, 11, 12], [11, 12]))
        row.update(diagnostic_name="coordinate_repetition_run", grain="SEQUENCE",
                   sequence_start_sample_index="11", sequence_end_sample_index="12")
        self.assertEqual(m["source_support"](row, self.obs),
                         ("RUN_WITH_FOLLOWING_CONTEXT", [11, 12, 13], [11, 12]))

    def test_direction_uses_four_observations_for_three_bearings(self):
        row = dict(diagnostic_name="paired_directional_sequence", grain="SEQUENCE",
                   from_sample_index="", to_sample_index="",
                   sequence_start_sample_index="10", sequence_end_sample_index="13")
        self.assertEqual(m["source_support"](row, self.obs)[1], [10, 11, 12, 13])
        row["sequence_end_sample_index"] = "12"
        with self.assertRaises(ValueError):
            m["source_support"](row, self.obs)

    def test_alignment_and_availability(self):
        for a, b, expected in (([1, 2], [1, 2], "EXACT"), ([1], [1, 2], "CONTAINED"),
                               ([1, 2], [2, 3], "PARTIAL"), ([1], [2], "DISJOINT"),
                               ([], [2], "NO_TARGET")):
            self.assertEqual(m["relation"](a, b), expected)
        base = dict(evidence_state="UNINFORMATIVE")
        self.assertEqual(m["availability"](dict(base, applicability="IMPLIED_SPEED_UNDEFINED")),
                         "UNAVAILABLE_REQUIRED_MEASUREMENT")
        self.assertEqual(m["availability"](dict(base, applicability="NO_RUN_AT_SELECTED_LENGTH")),
                         "UNINFORMATIVE_NATIVE_REASON")
        self.assertFalse(m["window_anchor"]({"from":"1", "to":"3"}, {1, 3}))


if __name__ == "__main__":
    unittest.main()
