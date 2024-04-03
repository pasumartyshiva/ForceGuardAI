import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import searchForBusinessAccounts from '@salesforce/apex/BusinessAccountFormApexController.searchForBusinessAccounts';
import saveProvider from '@salesforce/apex/BusinessAccountFormApexController.saveProvider';
import saveAccount from '@salesforce/apex/BusinessAccountFormApexController.saveAccount';


import { getRecord } from 'lightning/uiRecordApi';
const ACCOUNT_FIELDS = [
    'Account.Name',
    'Account.BillingStreet',
    'Account.BillingCity',
    'Account.BillingState',
    'Account.BillingPostalCode',
    'Account.BillingCountry',
];

import retrieveStates from '@salesforce/apex/NPISearchController.retrieveStates';

export default class BusinessAccountForm extends NavigationMixin(LightningElement) {
	
	@api 
    providerInfo;
	@api
	recordId;
	@api
	hideSearchButton = false; 
	@api
	hideModal = false;
	@api 
	hasRelatedAccount; 
	@api
	contextAccountId;
	@api
	baseUrl;

	@api
	searchForAccounts(){
		this.doBusinessAccountSearch();
	}
	@track
    showSpinner = true;
	@track
    accountResults = [];
	@track
	contextAccount; 
	npiSearch = true;
    currentState = true;
    showCreate = false; 
    showAccounts = false;
    baName = '';
    baStreet = '';
    baCity = '';
    baState = '';
    baPostalCode = '';
    baCountry = '';
    baLocationType = '';
    error = '';
    createdAccountId = '';
    providerType = '';
    accountsMap = {};
	allowProviderConnect = true;

	KEY_ENTER = 13;

	get containerClass(){
		return this.hideModal ? '' : 'slds-modal slds-fade-in-open';
	}

	get modalBodyClass(){
		return this.hideModal ? '' : 'slds-modal__content slds-p-around_medium';
	}

	get modalContainerClass(){
		return this.hideModal ? 'mobile' : 'slds-modal__container mobile'
	}

	get addressInputsRequired(){
		return this.showCreate ? !this.createdAccountId : false;
	}

	get addressInputsDisabled(){
		return this.createdAccountId ? true : false
	}

    @wire(getRecord, { recordId: '$contextAccountId', fields: ACCOUNT_FIELDS })
    wiredAccountType({ error, data }) {
        if (data) {
            this.contextAccount = data.fields;
			this.baName = this.contextAccount.Name.value;
			this.baStreet = this.contextAccount.BillingStreet.value;
			this.baCity = this.contextAccount.BillingCity.value;
			this.baState = this.contextAccount.BillingState.value;
			this.baPostalCode = this.contextAccount.BillingPostalCode.value;
			this.baCountry = this.contextAccount.BillingCountry.value;
			this.doBusinessAccountSearch();
			console.log(data.fields);
        } else{
			console.error(error);
		}
    }

	states;

	connectedCallback() {
		this.retrieveStates();
	}

	retrieveStates() {
		retrieveStates({})
		.then(retrievedStates => {
			this.states = [];
			for (var key in retrievedStates) {
				this.states.push({ label: key + ' - ' + retrievedStates[key], value: retrievedStates[key] });
            }
		})
		.catch(error => {
			console.error(error);
		})
		.finally(() => {
			this.showSpinner = false;
		});
	}

	doBusinessAccountSearch() {
		this.createdAccountId = '';
		this.showSpinner =  true;
		this.showAccounts = false;
		this.showCreate =  false;
		let baName = this.baName;
		let baAddress = {
			'street':this.baStreet,
			'city': this.baCity,
			'state': this.baState,
			'postalCode': this.baPostalCode,
			'country': this.baCountry
		}
 
		searchForBusinessAccounts({name: baName, address: baAddress}).then((res) => {
			if (res.length > 0) {
				this.accountResults =  res;
				this.setAccountsMap(res);
				this.showAccounts = true;
			} else {
				this.showCreate =  true;                   
			}
			this.showSpinner =  false; 
		}).catch((err)=>{
			this.showNotification("error","Error",'An error occurred, please refine your search and try again.');
				this.error = 'AN ERROR OCCURRED';
				this.showSpinner =  false;
		});
	}
 
	connectProvider(event) {
        this.showSpinner = true;
        let accountId;
        if (this.createdAccountId) {
            accountId = this.createdAccountId;
        } else {
            accountId = event.currentTarget.name
        }
        let providerInfo = {...this.providerInfo};
		providerInfo.accountId;
		providerInfo.providerType;
        providerInfo.accountId = accountId;
        providerInfo.providerType = this.providerType;

        saveProvider(providerInfo).then((res) => { 
			let provider = JSON.parse(res);
			this.dispatchEvent(new CustomEvent('providersaved', { detail: provider.Id }));
			
			if (this.createdAccountId) {
				this.showNotification("success","Success",'Account has been created and the provider has been added.');
			} else {
				this.showNotification("success","Success",'Provider has been successfully added to account.');
			}

			let matchedAccountIndex = this.accountResults.findIndex((accountResult)=>{
				return accountResult.Id == accountId;
			})
			this.allowProviderConnect = false;
			this.accountResults[matchedAccountIndex].providerId = provider.NPI__c;
        }).catch((err)=>{
			console.error(err);
			this.showNotification("error","Error",err.body.message);
                this.error = 'AN ERROR OCCURRED';
		}).finally(()=>{
			this.showSpinner =  false;
		});
     }

	viewAccount(event) {
		let accountId = event.target.dataset.id;
		let url = this.baseUrl + '/' + accountId;
		window.open(url, "_blank");
	}

	createAccount() {
        this.showSpinner= true;
        if (!this.addressIsValid()) {
            this.showSpinner =  false;
			this.showNotification("Warning","Missing fields",'Please fill out all fields');
        } else {
            let newAccount = {
                'name': this.baName,
                'street': this.baStreet,
                'city': this.baCity,
                'state': this.baState,
                'postalCode': this.baPostalCode,
                'country': this.baCountry,
                'locationType': this.baLocationType
            };
            saveAccount(newAccount).then((createdAccount) => {
				this.createdAccountId =  createdAccount;
				this.connectProvider();
            }).catch((err)=>{
				this.showNotification("error","Error",err.body.message);
						this.error = 'AN ERROR OCCURRED';
				this.showSpinner =  false;
			});
        }
	}
	//
	// handleShowToast(variant,title,message){
	// 	const event = new ShowToastEvent({
	// 		variant: variant,
	// 		title: title,
	// 		message: message,
	// 	});
	// 	this.dispatchEvent(event);
	// }

	handleNameChange(event){
		this.baName = event.target.value;
	}

	handleStreetChange(event){
		this.baStreet = event.target.value;
	}

	handleCityChange(event){
		this.baCity = event.target.value;
	}

	handleStateChange(event){
		this.baState = event.target.value;
	}
	handlePostalCodeChange(event){
		this.baPostalCode = event.target.value;
	}

	handleCountryChange(event){
		this.baCountry = event.target.value;
	}

	handleSearchOnEnterPress(event){
		if(event.which === this.KEY_ENTER){
			this.doBusinessAccountSearch();
		} 
	}

    closeBaForm() {
        this.dispatchEvent(new CustomEvent('close'));
	}

    setAccountsMap(acctList) {
        var accountsMap = this.accountsMap;
        var acct;
        for(acct in acctList) {
            var obj = acctList[acct];
            var acctName = obj['Id'].toString();
            var providerInfo = obj;
            accountsMap[acctName] = providerInfo;
        }
        this.accountsMap = accountsMap;
    }

	addressIsValid() {
		let allValid = [...this.template.querySelectorAll('lightning-input')]
		.reduce((validSoFar, inputCmp) => {
					inputCmp.reportValidity();
					return validSoFar && inputCmp.checkValidity();
		}, true);
         return allValid;
    }

	showNotification(variant, title, message) {
		const customToast = this.template.querySelector('c-ct-custom-toast');
		if (customToast) {
			customToast.showCustomNotice(title, message, variant);
		}
	}
}