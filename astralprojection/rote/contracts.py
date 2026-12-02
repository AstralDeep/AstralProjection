from typing import Optional, List
from pydantic import BaseModel, Field

class TerminalMonitor(BaseModel):
    """
    Contract for a read-only terminal observation session.
    Aligned with Spec 105/106 for decentralized mesh identity.
    """
    node_id: str = Field(..., description="The unique identity of the executing node (mesh key)")
    node_name: Optional[str] = Field(None, description="Friendly name of the peer/node")
    is_online: bool = Field(default=True, description="Current connectivity status of the executing peer")
    is_supported: bool = Field(default=True, description="Whether the current client supports terminal rendering")
    logs: List[str] = Field(default_factory=list, description="Bounded buffer of terminal output lines")
    
    @property
    def display_name(self) -> str:
        return self.node_name or f"Node[{self.node_id[:8]}]"

def build_terminal_monitor_view(node_id: str, logs: List[str], name: Optional[str] = None, online: bool = True) -> TerminalMonitor:
    """
    Helper to construct the monitor view model from kernel state.
    """
    return TerminalMonitor(
        node_id=node_id,
        node_name=name,
        is_online=online,
        logs=logs
    )
