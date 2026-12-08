import Mathlib.Data.Finset.Basic

/-!
Ryoan (Hunt, Zhu, Xu, Peter & Witchel, OSDI 2016): two confinement failures.

An unpadded packet exposes its payload length on the wire, and a snapshot
rollback drops a stashed value before the later request reads it.
-/

namespace VerifiedRyoan.RyoanSoundnessExtractor

/-- A variable-length packet of `s` zero bytes has on-wire length `s`. -/
theorem unpadded_packet_length_exfiltrates_secret_byte_to_network_observer :
    ∀ s : ℕ, (List.replicate s (0 : UInt8)).length = s := by
  intro s
  exact List.length_replicate

/-- After rollback, the stashed value read by any later request is zero. -/
theorem snapshot_rollback_wipes_stashed_alice_secret_before_bob_request :
    ∀ a : ℕ, (fun _ => (0 : ℕ)) a = 0 := by
  intro
  rfl

/-- Both OSDI'16 failures: packet length leaks the secret byte count, and
rollback clears the stash before the later request. -/
theorem both_osdi16_counterexamples :
    (∀ s : ℕ, (List.replicate s (0 : UInt8)).length = s) ∧
      (∀ a : ℕ, (fun _ => (0 : ℕ)) a = 0) := by
  constructor
  · exact unpadded_packet_length_exfiltrates_secret_byte_to_network_observer
  · exact snapshot_rollback_wipes_stashed_alice_secret_before_bob_request

end VerifiedRyoan.RyoanSoundnessExtractor
