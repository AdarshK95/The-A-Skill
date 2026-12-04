# The skill contracts (read by hooks/contract.sh at every stop).
# One contract per line: name|skills|evidence|missing
#   name      the contract's name; you set it in .a/project.md (contracts: <name>=allow-always) or allow it for one
#             turn by writing "allow <name> this turn" in your message
#   skills    the A Skill stages that trigger it this turn (comma separated): a command you typed (/a:<skill>), the
#             agent's Skill call a:<skill>, or a Read of skills/<skill>/SKILL.md by a running stage that reads it
#             (the reads line below); a Read to edit a skill file starts nothing
#   evidence  what must appear in the agent's own lines this turn (comma separated, any one is enough; your own
#             message never counts):
#             agent:<text>  an Agent call whose prompt starts with <text>
#             text:<text>   the agent's reply text contains <text>
#             write:<path>  a Write, Edit, MultiEdit or NotebookEdit of a file under <path> (<docs> is the records
#                           folder in .a/project.md); a Read or a shell command naming it does not count
#   missing   what the block tells the agent is missing
# The reads line: which running stage reads which skill's SKILL.md as one of its steps (stage:skill, comma separated).
# Lines starting with # are comments.

reads|plan:review,build:build-review|

review-subagent|review|agent:You review a plan you did not write,text:review not run|the plan review's fresh subagent (or the words "review not run")
build-review-fresh|build-review|agent:You review a finished build you did not write,text:cold self-review,text:self-check|the build review's fresh reviewer, or its "cold self-review" or "self-check" label
work-file-written|plan,rootcause,build,build-review,verify,close|write:<docs>/activity/|a write to the work file under <docs>/activity/
