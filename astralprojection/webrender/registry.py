"""
Registry for AstralProjection surfaces.
Maps surface names to their respective renderers and contracts.
"""
from typing import Dict, Any, Callable
from astralprojection.rote.contracts import TerminalMonitor

class SurfaceRegistry:
    def __init__(self):
        self._surfaces: Dict[str, Callable] = {}

    def register(self, name: str, handler: Callable):
        self._surfaces[name] = handler

    def get_handler(self, name: str):
        return self._surfaces.get(name)

# Global registry instance
registry = SurfaceRegistry()

def render_terminal_surface(data: Dict[str, Any]) -> TerminalMonitor:
    """
    Adapter for the terminal surface. 
    Consumes raw kernel data and returns a validated TerminalMonitor contract.
    """
    return TerminalMonitor(**data)

# Registering the terminal surface as requested in Issue #48
registry.register("terminal", render_terminal_surface)
