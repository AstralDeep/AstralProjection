"""
Registry for AstralProjection render targets and adapters.
Modified to include the interactive terminal surface.
"""
from typing import Dict, Type, Any

_ADAPTER_REGISTRY: Dict[str, Any] = {}

def register_adapter(surface_name: str, adapter_class: Any):
    """Registers a new adapter for a specific UI surface."""
    _ADAPTER_REGISTRY[surface_name] = adapter_class

def get_adapter(surface_name: str) -> Any:
    """Retrieves the adapter for a given surface."""
    adapter_cls = _ADAPTER_REGISTRY.get(surface_name)
    if not adapter_cls:
        raise ValueError(f"No adapter registered for surface: {surface_name}")
    return adapter_cls()

# Core surfaces
# 'terminal' is now registered via the terminal adapter module
import astralprojection.webrender.adapters.terminal
