import os
from dotenv import load_dotenv

load_dotenv()

valor = os.getenv("PRUEBA")
print(f"PRUEBA = {valor}")
