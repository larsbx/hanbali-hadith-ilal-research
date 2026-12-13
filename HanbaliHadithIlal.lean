import HanbaliFormalKernel
import Hadith.Isnad
import Hadith.ClassicalCriteria
import Hadith.Turuq

/-! A provenance-aware admission boundary for the existing IDA chain calculus.
The returned score is prima facie, never an intrinsic report classification. -/
namespace Hanbali.HadithIlal

structure WitnessedLink where
  link : _root_.Hadith.Link
  source : Hanbali.SourceRef
  status : Hanbali.EvidenceStatus

def allAttested : List WitnessedLink → Bool
  | [] => true
  | l :: ls =>
    Hanbali.candidateAttested (⟨(), l.source, l.status⟩ : Hanbali.Candidate Unit) &&
      allAttested ls

def reviewedChainScore
    (p : _root_.Hadith.Policy) (coverage : Hanbali.Coverage)
    (links : List WitnessedLink) : Option _root_.Hadith.Verdict :=
  match coverage with
  | .incomplete => none
  | .certified =>
    match links with
    | [] => none
    | l :: ls =>
      if allAttested (l :: ls) then
        some (_root_.Hadith.Isnad.verdict p ((l :: ls).map (·.link)))
      else none

theorem incomplete_chain_withheld
    (p : _root_.Hadith.Policy) (links : List WitnessedLink) :
    reviewedChainScore p .incomplete links = none := rfl

theorem empty_chain_withheld (p : _root_.Hadith.Policy) :
    reviewedChainScore p .certified [] = none := rfl

theorem unreviewed_head_withheld (p : _root_.Hadith.Policy)
    (l : WitnessedLink) (ls : List WitnessedLink) (h : l.status = .unreviewed) :
    reviewedChainScore p .certified (l :: ls) = none := by
  simp [reviewedChainScore, allAttested, Hanbali.candidateAttested, h]

theorem contested_head_withheld (p : _root_.Hadith.Policy)
    (l : WitnessedLink) (ls : List WitnessedLink) (h : l.status = .contested) :
    reviewedChainScore p .certified (l :: ls) = none := by
  simp [reviewedChainScore, allAttested, Hanbali.candidateAttested, h]

theorem rejected_head_withheld (p : _root_.Hadith.Policy)
    (l : WitnessedLink) (ls : List WitnessedLink) (h : l.status = .rejected) :
    reviewedChainScore p .certified (l :: ls) = none := by
  simp [reviewedChainScore, allAttested, Hanbali.candidateAttested, h]

theorem admitted_is_upstream (p : _root_.Hadith.Policy)
    (l : WitnessedLink) (ls : List WitnessedLink)
    (h : allAttested (l :: ls) = true) :
    reviewedChainScore p .certified (l :: ls) =
      some (_root_.Hadith.Isnad.verdict p ((l :: ls).map (·.link))) := by
  simp [reviewedChainScore, h]

#print axioms incomplete_chain_withheld
#print axioms empty_chain_withheld
#print axioms contested_head_withheld
#print axioms admitted_is_upstream


-- Synthetic byte-range metadata, not authentic historical records.
private def sampleRef : Hanbali.SourceRef :=
  ⟨1, List.replicate 32 0, 100, 8, 12, List.replicate 32 0⟩

private def sample : WitnessedLink :=
  ⟨{ rawi := .thiqa }, sampleRef, .attested⟩

example : reviewedChainScore _root_.Hadith.Policy.ibnHajar .certified [sample] =
    some (_root_.Hadith.Isnad.verdict _root_.Hadith.Policy.ibnHajar [sample.link]) := by decide
example : reviewedChainScore _root_.Hadith.Policy.ibnHajar .certified
    [sample, { sample with status := .unreviewed }] = none := by decide
example : reviewedChainScore _root_.Hadith.Policy.ibnHajar .certified
    [{ sample with source := { sampleRef with passageEnd := 101 } }] = none := by decide
example : reviewedChainScore _root_.Hadith.Policy.ibnHajar .certified [] = none := by decide

end Hanbali.HadithIlal
