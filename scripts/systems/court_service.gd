extends Node
## Roleplay case workflow. This is local simulation, not legal or production enforcement.
signal case_updated(case_record: Dictionary)
var cases: Dictionary = {}
var next_case_id := 1
func file_case(officer_id: String, suspect_id: String, charge: String, evidence: Array[String]) -> int:
    if officer_id.is_empty() or suspect_id.is_empty() or charge.strip_edges().is_empty(): return -1
    var id := next_case_id
    next_case_id += 1
    var c := {"id":id,"officer":officer_id,"suspect":suspect_id,"charge":charge.strip_edges(),"evidence":evidence.duplicate(),"status":"filed","judge":"","verdict":"","sentence_seconds":0,"created":Time.get_datetime_string_from_system()}
    cases[id] = c
    case_updated.emit(c.duplicate(true))
    return id
func assign_judge(case_id: int, judge_id: String) -> bool:
    if not cases.has(case_id) or judge_id.is_empty(): return false
    var c: Dictionary = cases[case_id]
    if c.status != "filed": return false
    c.judge = judge_id
    c.status = "hearing"
    case_updated.emit(c.duplicate(true))
    return true
func issue_verdict(case_id: int, judge_id: String, verdict: String, sentence_seconds: int) -> bool:
    if not cases.has(case_id): return false
    var c: Dictionary = cases[case_id]
    if c.status != "hearing" or str(c.judge) != judge_id: return false
    if verdict not in ["guilty","not_guilty","dismissed"]: return false
    c.verdict = verdict
    c.sentence_seconds = clampi(sentence_seconds, 0, 86400)
    c.status = "closed"
    case_updated.emit(c.duplicate(true))
    return true
