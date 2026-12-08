/-!
Ryoan (Hunt, Zhu, Xu, Peter & Witchel, OSDI 2016): fixed-byte padded output.

Every wire frame is truncated or zero-padded to a constant byte budget, so the
on-wire length no longer depends on the payload length.
-/

namespace VerifiedRyoan.FixedSizeDeterministicIOConfinement

/-- Truncate `payload` to `B_const` bytes, then pad with zeros up to `B_const`. -/
def wireFrame (B_const : Nat) (payload : List UInt8) : List UInt8 :=
  payload.take B_const ++ List.replicate (B_const - min payload.length B_const) 0

/-- Every padded frame has length exactly `B_const`. -/
theorem wireFrame_length (B_const : Nat) (payload : List UInt8) :
    (wireFrame B_const payload).length = B_const := by
  unfold wireFrame
  rw [List.length_append, List.length_take, List.length_replicate]
  have hmin : min B_const payload.length = min payload.length B_const := Nat.min_comm _ _
  rw [hmin]
  exact Nat.add_sub_cancel' (Nat.min_le_right payload.length B_const)

/-- Any two payloads yield wire frames of the same length. -/
theorem wireFrame_length_independent (B_const : Nat) (p1 p2 : List UInt8) :
    (wireFrame B_const p1).length = (wireFrame B_const p2).length := by
  rw [wireFrame_length B_const p1, wireFrame_length B_const p2]

/-- Constant-size padding erases the payload-length covert channel: any two
payloads produce wire frames of equal length `B_const`. -/
theorem constant_size_frame_padding_erases_payload_length_signal :
    ∀ (B_const : Nat) (p1 p2 : List UInt8),
      (wireFrame B_const p1).length = B_const ∧
        (wireFrame B_const p1).length = (wireFrame B_const p2).length := by
  intro B_const p1 p2
  constructor
  · exact wireFrame_length B_const p1
  · exact wireFrame_length_independent B_const p1 p2

end VerifiedRyoan.FixedSizeDeterministicIOConfinement
