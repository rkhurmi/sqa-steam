import os
import sys

# Put the project root on the import path, so the tests can use "from backend.src... import ...".
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")))
