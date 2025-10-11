import sys, requests, time, getpass, os, logging, datetime, csv
if len(sys.argv) != 2:
    print("Uso: python verificar_correo.py correo@example.com")
    sys.exit(1)

correo = sys.argv[1] 

if not os.path.exists("apikey.txt"):
    print("🔐 No se encontró el archivo apikey.txt.")
    clave = getpass.getpass("Ingresa tu API key: ")
    with open("apikey.txt", "w") as archivo:
        archivo.write(clave.strip())

try:
    with open("apikey.txt", "r") as archivo:
        api_key = archivo.read().strip()
except FileNotFoundError:
    print("Error: No se encontró el archivo apikey.txt")
    sys.exit(1)

url = f"https://haveibeenpwned.com/api/v3/breachedaccount/{correo}"

headers = {
    "hibp-api-key": api_key,
    "user-agent": "PythonScript"
}

response = requests.get(url, headers=headers)

logging.basicConfig(
    filename="registro.log",
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)


if response.status_code == 200:
    brechas = response.json()
    logging.info(f"Consulta exitosa para {correo}. Brechas encontradas: {len(brechas)}")
    
   
    for i, brecha in enumerate(brechas[:3]):
        nombre = brecha['Name']
        detalle_url = f"https://haveibeenpwned.com/api/v3/breach/{nombre}"
        detalle_resp = requests.get(detalle_url, headers=headers)
       
        if detalle_resp.status_code == 200:
            detalle = detalle_resp.json()
            
            with open("reporte.csv", "a", newline='', encoding="utf-8") as archivo_csv:
                writer = csv.writer(archivo_csv)
                writer.writerow(["Título", "Dominio", "Fecha de Brecha", "Datos Comprometidos",  
                    "Verificada", "Sensible"])
                writer.writerow([detalle.get('Title'), detalle.get('BreachDate'), detalle.get('AddedDate'), ', '.join(detalle.get('DataClasses', [])),  
                    "Verificada", "Sensible"])
            
           
           
            
            #(f"Descripción: {detalle.get('Description')[:300]}...\n")
            ("-" * 60)
        else:
            print(f"No se pudo obtener detalles de la brecha: {nombre}")
        if i < 2:
            print("Esperando 10 segundos antes de la siguiente consulta...\n")
            time.sleep(10)
elif response.status_code == 404:
    logging.info(f"Consulta exitosa para {correo}. No se encontraron brechas.")
elif response.status_code == 401:
    logging.error("Error 401: API key inválida.")
else:
    logging.error(f"Error inesperado. Código de estado: {response.status_code}") 
