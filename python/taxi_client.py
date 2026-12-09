
import os
import json
from pathlib import Path
from dotenv import load_dotenv
from web3 import Web3

# Load settings from the main project folder
PROJECT_FOLDER = Path(__file__).resolve().parent.parent
load_dotenv(PROJECT_FOLDER / ".env")

RPC_URL = os.getenv("GANACHE_URL")
CONTRACT_ADDRESS = os.getenv("CONTRACT_ADDRESS")

if not RPC_URL or not CONTRACT_ADDRESS:
    raise ValueError("Check GANACHE_URL and CONTRACT_ADDRESS in .env")

# Connect Python to Ganache
web3 = Web3(Web3.HTTPProvider(RPC_URL))

if not web3.is_connected():
    raise ConnectionError("Could not connect to Ganache")

print("Connected to Ganache!")
print("Latest block:", web3.eth.block_number)

# Load the smart contract ABI
abi_file = Path(__file__).resolve().parent / "contract_abi.json"

with open(abi_file, "r", encoding="utf-8") as file:
    contract_abi = json.load(file)

# Connect to the deployed contract
contract = web3.eth.contract(
    address=Web3.to_checksum_address(CONTRACT_ADDRESS),
    abi=contract_abi
)

print("Connected to UrbanMoveTaxi!")
print("Next booking ID:", contract.functions.nextBookingId().call())
print("Contract balance:", web3.from_wei(
    contract.functions.getContractBalance().call(), "ether"
), "ETH")

# Display available Ganache accounts
accounts = web3.eth.accounts

print("\nGanache test accounts:")
for number, account in enumerate(accounts):
    print(number, account)
