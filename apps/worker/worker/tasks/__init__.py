"""Built-in task stub registration for ReelVani video pipeline."""
from worker.runner import WorkerRunner
from worker.tasks import analyze, render, thumbnail, transcribe

DEFAULT_TASKS = {
    transcribe.TASK_NAME: transcribe.handle,
    analyze.TASK_NAME: analyze.handle,
    render.TASK_NAME: render.handle,
    thumbnail.TASK_NAME: thumbnail.handle,
}


def build_default_runner() -> WorkerRunner:
    runner = WorkerRunner()
    for name, handler in DEFAULT_TASKS.items():
        runner.register(name, handler)
    return runner


__all__ = ["DEFAULT_TASKS", "build_default_runner"]
