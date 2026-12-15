from pathlib import Path
from web3 import Web3
from solcx import install_solc, compile_source
from web3.exceptions import ContractLogicError
w = Web3(Web3.HTTPProvider('http://127.0.0.1:7545'))
assert w.is_connected(), 'Start Ganache on port 7545'
admin, passenger, driver, stranger = w.eth.accounts[:4]
install_solc('0.8.24')
compiled = compile_source((Path(__file__).parent/'contracts/UrbanMove.sol').read_text(), solc_version='0.8.24', output_values=['abi','bin'], evm_version='paris')
a = compiled['<stdin>:UrbanMove']
def tx(fn, sender, value=0):
    receipt = w.eth.wait_for_transaction_receipt(fn.transact({'from':sender,'value':value}))
    assert receipt.status == 1
    return receipt
receipt = tx(w.eth.contract(abi=a['abi'],bytecode=a['bin']).constructor(),admin)
c = w.eth.contract(address=receipt.contractAddress,abi=a['abi']); f=c.functions
print('Deployed:',c.address)
def reject(label, fn, sender, value=0):
    try: fn.call({'from':sender,'value':value})
    except (ContractLogicError, ValueError): print('PASS rejected:',label)
    else: raise AssertionError(label)
def state(i, expected):
    actual=f.rides(i).call()[-1]; assert actual==expected; print('Ride',i,'state',actual)
D=w.to_wei(1,'ether'); F=w.to_wei('0.6','ether')
reject('unverified driver',f.book(driver),passenger,D)
reject('unauthorised verification',f.verifyDriver(driver,True),stranger)
tx(f.verifyDriver(driver,True),admin)
reject('zero deposit',f.book(driver),passenger)
tx(f.book(driver),passenger,D); state(0,0)
reject('wrong driver',f.accept(0),stranger)
tx(f.accept(0),driver); state(0,1)
tx(f.start(0),driver); state(0,2)
reject('fare above deposit',f.complete(0,D+1),driver)
tx(f.complete(0,F),driver); state(0,3)
reject('wrong confirmer',f.confirm(0),driver)
tx(f.confirm(0),passenger); state(0,4)
assert f.credits(driver).call()==F and f.credits(passenger).call()==D-F
reject('double payment',f.confirm(0),passenger)
tx(f.withdraw(),driver); tx(f.withdraw(),passenger)
reject('double withdrawal',f.withdraw(),driver)
tx(f.book(driver),passenger,D); tx(f.cancel(1),passenger); state(1,5); tx(f.withdraw(),passenger)
tx(f.book(driver),passenger,D); tx(f.accept(2),driver); tx(f.start(2),driver); tx(f.dispute(2),passenger); state(2,6)
reject('unauthorised resolution',f.resolve(2,F),stranger)
tx(f.resolve(2,F),admin); state(2,4); tx(f.withdraw(),driver); tx(f.withdraw(),passenger)
assert w.eth.get_balance(c.address)==0
print('All scripted checks passed')
