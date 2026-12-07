"""Back End package. Makes "from backend import BackEnd" work now the code is in backend/src."""


def __getattr__(name: str):
    """
    Look up BackEnd or main in backend/src/backend.py the first time it is asked for.
    Importing it only then avoids a warning from "python3 -m backend.src.backend".

    Parameters:
        name - the attribute being looked up
    Returns the BackEnd class or the main function.
    """
    if name in ("BackEnd", "main"):
        from backend.src import backend as entry_point
        return getattr(entry_point, name)
    raise AttributeError(f"module 'backend' has no attribute '{name}'")
