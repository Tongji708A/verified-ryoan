import Mathlib.Data.Finset.Basic

/-!
Ryoan (Hunt, Zhu, Xu, Peter & Witchel, OSDI 2016): secrecy labels on a
dataflow DAG. Each stage's output label is the union of its code label and
its incoming label, so a user identifier present at the source remains in
every downstream stage label.
-/

namespace VerifiedRyoan.DAGLabelTaintPropagation

/-- Output secrecy label of one DAG stage. -/
def stageLabel (codeLabel inLabel : Finset ℕ) : Finset ℕ :=
  codeLabel ∪ inLabel

/-- A user identifier in a stage input stays in that stage's output label. -/
theorem user_taint_persists_across_one_stage
    (codeLabel inLabel : Finset ℕ) (user_id : ℕ) (h : user_id ∈ inLabel) :
    user_id ∈ stageLabel codeLabel inLabel := by
  unfold stageLabel
  exact Finset.mem_union_right codeLabel h

/-- A user identifier in the source input stays in the label after any two
stages, regardless of the code labels on those stages. -/
theorem user_taint_persists_across_arbitrary_two_stage_pipeline
    (code1 code2 in0 : Finset ℕ) (user_id : ℕ) (h : user_id ∈ in0) :
    user_id ∈ stageLabel code2 (stageLabel code1 in0) := by
  exact user_taint_persists_across_one_stage code2 (stageLabel code1 in0) user_id
    (user_taint_persists_across_one_stage code1 in0 user_id h)

/-- A user identifier in the source input stays in the label after any three
stages. -/
theorem user_taint_persists_across_three_stage_pipeline
    (code1 code2 code3 in0 : Finset ℕ) (user_id : ℕ) (h : user_id ∈ in0) :
    user_id ∈ stageLabel code3 (stageLabel code2 (stageLabel code1 in0)) := by
  exact user_taint_persists_across_one_stage code3
      (stageLabel code2 (stageLabel code1 in0)) user_id
    (user_taint_persists_across_arbitrary_two_stage_pipeline code1 code2 in0 user_id h)

end VerifiedRyoan.DAGLabelTaintPropagation
