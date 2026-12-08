---@meta

---Handle returned by `Timer.after`, `Timer.every` and `Timer.tween` (knife.timer)
---@class TimerHandle
---@field remove fun(self: TimerHandle): TimerHandle Cancels the timer; its callbacks never run
---@field finish fun(self: TimerHandle, callback: function): TimerHandle Sets a function to be called when the timer completes
