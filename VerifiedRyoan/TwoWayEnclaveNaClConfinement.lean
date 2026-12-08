/-!
Ryoan (Hunt, Zhu, Xu, Peter & Witchel, OSDI 2016): two-way confinement.

An enclave is confined from an untrusted cloud OS by Intel SGX, and an
untrusted module inside the enclave is confined by NaCl software fault isolation.
Exfiltration is possible exactly when the cloud OS is untrusted and SGX is
absent, or the enclave module is untrusted and NaCl SFI is absent.
-/

namespace VerifiedRyoan.TwoWayEnclaveNaClConfinement

/-- Whether a principal can exfiltrate data given the two confinement mechanisms.

`hasSGX` protects against an untrusted cloud OS (`isCloudOS`).
`hasNaClSFI` protects against an untrusted enclave module (`isUntrustedApp`). -/
def canExfiltrate (hasSGX hasNaClSFI isCloudOS isUntrustedApp : Bool) : Bool :=
  (isCloudOS && !hasSGX) || (isUntrustedApp && !hasNaClSFI)

/-- SGX present and NaCl SFI present: no combination of cloud OS and module
trust yields exfiltration. -/
theorem both_mechanisms_block (c a : Bool) :
    canExfiltrate true true c a = false := by
  cases c <;> cases a <;> rfl

/-- NaCl SFI absent: an untrusted module exfiltrates even when the cloud OS
is trusted and SGX is present. -/
theorem missing_nacl_sfi_leaks_untrusted_module :
    canExfiltrate true false false true = true := rfl

/-- SGX absent: an untrusted cloud OS exfiltrates even when the module is
trusted and NaCl SFI is present. -/
theorem missing_sgx_leaks_untrusted_cloud :
    canExfiltrate false true true false = true := rfl

/-- With both SGX and NaCl SFI, neither the cloud OS nor the enclave module can
exfiltrate. Dropping either mechanism re-opens the corresponding direction. -/
theorem ryoan_blocks_both_untrusted_cloud_and_untrusted_enclave_module :
    (∀ c a : Bool, canExfiltrate true true c a = false) ∧
      canExfiltrate true false false true = true ∧
        canExfiltrate false true true false = true :=
  ⟨both_mechanisms_block, missing_nacl_sfi_leaks_untrusted_module,
    missing_sgx_leaks_untrusted_cloud⟩

end VerifiedRyoan.TwoWayEnclaveNaClConfinement
