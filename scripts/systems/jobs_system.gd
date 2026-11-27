extends RefCounted
class_name WiseJobsSystem

const JOBS := {
 "delivery":{"min":250,"max":600,"cooldown":45},
 "taxi":{"min":300,"max":900,"cooldown":60},
 "mechanic":{"min":350,"max":850,"cooldown":60},
 "trucker":{"min":600,"max":1500,"cooldown":120},
 "farmer":{"min":250,"max":700,"cooldown":60},
 "fisher":{"min":200,"max":650,"cooldown":60}}

static func calculate_reward(job_id: String, quality: float, completed_objectives: int) -> int:
    if not JOBS.has(job_id) or completed_objectives < 1: return 0
    var job: Dictionary = JOBS[job_id]
    var q := clampf(quality, 0.0, 1.0)
    return int(round(lerpf(float(job.min), float(job.max), q) * minf(1.0, completed_objectives / 3.0)))
