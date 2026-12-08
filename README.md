# Verified Ryoan Distributed Enclave Sandbox Confining Untrusted Code on Secret Data in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-ryoan/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-ryoan/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Ryoan: A Distributed Sandbox for Untrusted Computation on Secret Data* by Tyler Hunt, Zhiting Zhu, Yuanzhong Xu, Simon Peter, and Emmett Witchel (12th USENIX Symposium on Operating Systems Design and Implementation — OSDI 2016, pp. 533–549), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Ryoan** (13 machine-checked declarations across 4 modules, kernel trust level 0):

- **Dual-Boundary Confinement (`SGX ∧ NaCl SFI`) (`TwoWayEnclaveNaClConfinement.lean`)**: Formalizes `2`-sided isolation matrix.
- **Monotone Union Taint-Label Lattice Across Pipeline DAG (`DAGLabelTaintPropagation.lean`)**: Proves `user_id ∈ L_in → user_id ∈ L_out` transitivity.
- **Zero Output-Length Mutual Information Under Constant `B_const` Padding (`FixedSizeDeterministicIOConfinement.lean`)**: Proves `(wireFrame B_const p1).length = (wireFrame B_const p2).length = B_const`.
- **Variable-Length Packet Exfiltration & Cross-User Heap Persistence Counterexamples (`RyoanSoundnessExtractor.lean`)**: Machine-checks why Ryoan rolls back mutable heap state after every request.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Ryoan's OSDI'16 inverted threat model: both the cloud OS AND the **application code inside the enclave** are untrusted by the data owner! SGX stops the cloud OS while in-enclave NaCl SFI stops the untrusted app! | `both_mechanisms_block`, `missing_nacl_sfi_leaks_untrusted_module`, `missing_sgx_leaks_untrusted_cloud`, `ryoan_blocks_both_untrusted_cloud_and_untrusted_enclave_module` | [`TwoWayEnclaveNaClConfinement.lean`](VerifiedRyoan/TwoWayEnclaveNaClConfinement.lean) |
| Ryoan's distributed dataflow label lattice (`L_out = L_code ∪ L_in`): propagating user & provider secrecy taint labels across pipeline stages! | `user_taint_persists_across_one_stage`, `user_taint_persists_across_arbitrary_two_stage_pipeline`, `user_taint_persists_across_three_stage_pipeline` | [`DAGLabelTaintPropagation.lean`](VerifiedRyoan/DAGLabelTaintPropagation.lean) |
| Enforcing fixed-byte padded messages (`|msg_out| = B_const`) so untrusted code cannot encode user secrets in packet lengths! | `wireFrame_length`, `wireFrame_length_independent`, `constant_size_frame_padding_erases_payload_length_signal` | [`FixedSizeDeterministicIOConfinement.lean`](VerifiedRyoan/FixedSizeDeterministicIOConfinement.lean) |
| TWO OSDI'16 counterexamples: (1) **Variable-Length Output Packets Exfiltrate User Secret Bytes Directly**, and (2) **Persistent Heap Across Requests Leaks Alice's Secret Into Bob's Request Without Checkpoint Rollback!** | `unpadded_packet_length_exfiltrates_secret_byte_to_network_observer`, `snapshot_rollback_wipes_stashed_alice_secret_before_bob_request`, `both_osdi16_counterexamples` | [`RyoanSoundnessExtractor.lean`](VerifiedRyoan/RyoanSoundnessExtractor.lean) |

Total machine-checked declarations audited: **13** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why SGX Alone Cannot Protect User Data From *Untrusted* Enclave Code — Requiring NaCl SFI *Inside* SGX + Post-Request Snapshot Rollback! ([`TwoWayEnclaveNaClConfinement.lean`](VerifiedRyoan/TwoWayEnclaveNaClConfinement.lean))**:
   - **Open Problem During Verification**: What if a hospital wants to run a closed-source third-party model on patient scans without trusting **either** AWS **or** the model vendor?
   - **Our Solution**: Ryoan runs a tiny attested NaCl SFI supervisor inside SGX that taints patient inputs, pads all inter-stage packets to fixed `B_const` bytes, and **rolls mutable heap memory back to a clean checkpoint** before the next request!
2. **Why Retaining Heap State Across Requests Leaks Alice's Data to Colluding User Bob ([`RyoanSoundnessExtractor.lean`](VerifiedRyoan/RyoanSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Without per-request rollback, untrusted model code stashes Alice's secret in RAM and writes it into Bob's output!

## Scope

This repository mechanizes Ryoan's two-way SGX+NaCl confinement model, monotone DAG taint-label propagation, constant-size packet covert-channel elimination, and variable-size / cross-user heap persistence exfiltration counterexamples.

## Axiom Audit

[`VerifiedRyoan/Audit/Axioms.lean`](VerifiedRyoan/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedRyoan/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_ryoan,
  author       = {Xu, Hao},
  title        = {{Verified Ryoan}: A {Lean~4} Formalization of `2`-Way Sandbox-Inside-Enclave Confinement (`NaCl SFI Confining Untrusted ML Module *Inside* Hardware SGX Enclave Protecting User Secret Data *From* Untrusted Cloud!`), Monotone Union DAG Taint Labels, Fixed-Size Deterministic I/O Covert-Channel Elimination, and Variable-Length / Stateful-Heap Exfiltration Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-ryoan}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Ryoan: A Distributed Sandbox for Untrusted Computation on Secret Data* by Tyler Hunt, Zhiting Zhu, Yuanzhong Xu, Simon Peter, and Emmett Witchel (12th USENIX Symposium on Operating Systems Design and Implementation — OSDI 2016, pp. 533–549). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
