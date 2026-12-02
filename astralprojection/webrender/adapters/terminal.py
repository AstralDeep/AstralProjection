from typing import Any, Dict, Optional
from astralprojection.webrender.registry import register_adapter
from astralprojection.webrender.contracts import TerminalPanelAction
from astralprojection.rote.session import RoteSessionManager

class TerminalAdapter:
    """
    Adapter that bridges the terminal_panel UI contract with the 
    underlying ROTE (Remote Operations & Terminal Emulation) session.
    """
    
    def __init__(self, session_manager: Optional[RoteSessionManager] = None):
        self.session_manager = session_manager or RoteSessionManager()

    async def dispatch(self, context: Dict[str, Any], action: Dict[str, Any]) -> Dict[str, Any]:
        """
        Main entry point for terminal actions sent from the web client.
        Uses mesh identity from context (Spec 105/106).
        """
        action_type = action.get("type")
        session_id = action.get("session_id")
        payload = action.get("payload", {})

        # Verify mesh ticket presence in context
        if not context.get("mesh_ticket"):
            return {"status": "error", "message": "Unauthorized: Missing mesh ticket"}

        if action_type == TerminalPanelAction.INPUT:
            return await self._handle_input(session_id, payload.get("data", ""))
        
        elif action_type == TerminalPanelAction.RESIZE:
            return await self._handle_resize(
                session_id, 
                rows=payload.get("rows", 24), 
                cols=payload.get("cols", 80)
            )
        
        elif action_type == TerminalPanelAction.INTERRUPT:
            return await self._handle_interrupt(session_id)
        
        elif action_type == TerminalPanelAction.CLOSE:
            return await self._handle_close(session_id)
        
        return {"status": "error", "message": f"Unknown terminal action: {action_type}"}

    async def _handle_input(self, session_id: str, data: str) -> Dict[str, Any]:
        # Bounded input handling for keyboard and paste
        success = await self.session_manager.send_stdin(session_id, data)
        return {"status": "success" if success else "error"}

    async def _handle_resize(self, session_id: str, rows: int, cols: int) -> Dict[str, Any]:
        success = await self.session_manager.resize_pty(session_id, rows, cols)
        return {"status": "success" if success else "error"}

    async def _handle_interrupt(self, session_id: str) -> Dict[str, Any]:
        # Sends SIGINT to the remote process via AstralKernel
        success = await self.session_manager.send_signal(session_id, "SIGINT")
        return {"status": "success" if success else "error"}

    async def _handle_close(self, session_id: str) -> Dict[str, Any]:
        success = await self.session_manager.terminate_session(session_id)
        return {"status": "success" if success else "error"}

# Register the adapter for the 'terminal' surface
register_adapter("terminal", TerminalAdapter)
