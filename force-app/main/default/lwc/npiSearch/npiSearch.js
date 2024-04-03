import { LightningElement, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getProvidersFromNPI from '@salesforce/apex/NPISearchController.getProvidersFromNPI';
import saveProvider from '@salesforce/apex/NPISearchController.saveProvider';
import retrieveStates from '@salesforce/apex/NPISearchController.retrieveStates';
import getDefaultUrl from '@salesforce/apex/NPISearchController.getDefaultUrl';

export default class NpiSearch extends NavigationMixin(LightningElement) {

	@api
	hideSubmitButton = false;
	@api
	hideNPISearchWhileSearchingFacility = false; 
	@api
	recordTypeId; 	
	@api 
	accountId; 
	@api
	submitProvider(){
		this.onSubmitProvider();
	}
	@api
	searchForAccounts(){
		this.template.querySelector('c-business-account-form').searchForAccounts();
	}

	baseUrl = '';

	number = '';
	firstName = '';
	lastName = '';
	companyName = '';
	city= '';
	state= '';
	showBaForm = false;
	showProvider = true;
	contactId = '';
	spinner = true;
	showExistingProvidersList= false;
	showNPIResults= false;
	NPIError= false;
	showFormError = false;

	existingProviders= [];
	provider= {};
	npiResults= [];
	npiMap = {};

	KEY_ENTER = 13;

	get hasRelatedAccount(){
		return (this.accountId && this.accountId.startsWith('001'));
	}
	
	get npiHasResults(){
		return this.npiResults.length > 0; 
	}
	get specialties() {
		return ['',
		'Physician',
    	'Nurse',
		'Physician Assistant',
    	'Therapist',
    	'Orthopaedic',
    	'Family Medicine',
    	'Internal Medicine'];
    }

	get showNPISearch(){
		return !(this.showBaForm && this.hideNPISearchWhileSearchingFacility);
	}

    states;

	connectedCallback() {
		this.retrieveStates();
		this.getDefaultUrl();
	}

	retrieveStates() {
		retrieveStates({})
		.then(retrievedStates => {
			this.states = [];
			for (var key in retrievedStates) {
				this.states.push({ label: key, value: key });
            }
		})
		.catch(error => {
			console.error(error);
		})
		.finally(() => {
			this.spinner = false;
		});
	}

	getDefaultUrl() {
		getDefaultUrl({})
			.then(baseUrl => {
				this.baseUrl = baseUrl;
			})
			.catch(error => {
				console.error(error);
			})
			.finally(() => {
				this.spinner = false;
			});
	}

	onSubmitProvider() {
		let params = new Map();

		// Reset errors and results

		if (this.checkValidForm() == false) {
			this.showFormError = true;
			return;
		}

		this.showFormError = false;
		this.showNPIResults = false;
		this.NPIError = false;


		params['type'] = this.type;
		params['first_name'] = this.firstName;
		params['last_name'] = this.lastName;
		params['number'] = this.number;
		params['city'] = this.city;
		params['state'] = this.state.substring(0, 2);
		params['specialty'] = this.specialty;

        this.spinner = true;
        getProvidersFromNPI({'params' : params})
        .then((providers) => {
            if(providers !== null) {
                this.npiResults= providers;
                this.setNpiMap(providers);
                this.showNPIResults = true;
            }else {
                this.NPIError = true;
            }
                this.spinner = false;
		})
		.catch(error => {
			console.error(error);
			this.showNotification('error',
				'Error',
				error.body.message);
			this.spinner = false;
		});
	}

	addDoctor(event) {
		var npiResults = this.npiResults;
		var npi = event.target.name.substring(4).trim();
		var npiVal = npi.toString();
		var npiMap = this.npiMap;

		var firstName = npiMap[npiVal]['firstName'];
		var middleName = npiMap[npiVal]['middleName'];
		var lastName = npiMap[npiVal]['lastName'];
		var npi = npiMap[npiVal]['npi'];
		var specialty = npiMap[npiVal]['specialty'];
		var credential = npiMap[npiVal]['credential'];
		var locationStreet = npiMap[npiVal]['locationStreet'];
		var locationCity = npiMap[npiVal]['locationCity'];
		var locationState = npiMap[npiVal]['locationState'];
		var locationCountry = npiMap[npiVal]['locationCountry'];
		var locationPostal = npiMap[npiVal]['locationPostal'];
		var mailingStreet = npiMap[npiVal]['mailingStreet'];
		var mailingCity = npiMap[npiVal]['mailingCity'];
		var mailingState = npiMap[npiVal]['mailingState'];
		var mailingCountry = npiMap[npiVal]['mailingCountry'];
		var mailingPostal = npiMap[npiVal]['mailingPostal'];			
		var phone = npiMap[npiVal]['phone'];
		var otherPhone = npiMap[npiVal]['otherPhone'];

		var params = {'firstName' : firstName, 'middleName' : middleName, 'lastName' : lastName, 'npi' : npi, 
			'specialty' : specialty, 'credential' : credential, 'locationStreet' : locationStreet,
			'locationCity' : locationCity, 'locationState' : locationState, 'locationCountry' : locationCountry,
			'locationPostal' : locationPostal, 'phone' : phone, 'otherPhone' : otherPhone, 'mailingStreet' : mailingStreet,
			'mailingCity' : mailingCity, 'mailingState' : mailingState, 'mailingCountry' : mailingCountry,
			'mailingPostal' : mailingPostal};

		saveProvider({'params':params})
			.then((provider) => {
				this.showNotification('success',
					'Success!',
					'Provider has been successfully added');
				
				// -- Any with the NPI set we will set the sfid.
				for(var i = 0; i < npiResults.length; i++ ) {
					if(npiResults[i].npi == provider.NPI_Number__c) {
						npiResults[i].sfId = provider.Id;
						
						console.log('Setting Provider ID for ' + provider.NPI_Number__c + ' - ' + provider.Id);
					}
				}
				
				this.npiResults = npiResults;
			}).catch((err)=>{
				this.showNotification('error',
					'Error',
					'We had a problem adding this provider. Please check if this provider already exists or try again');
			});
	}
    
    viewDoctor(event) {
		let contactId = event.target.dataset.id;
		let url = this.baseUrl + '/' + contactId;
		window.open(url, "_self");
	}

    openBaForm(event) {
		let npi = event.target.dataset.id;
        let npiMap = this.npiMap;
        this.provider = npiMap[npi];
		console.log('selected provider = ' + JSON.stringify(this.provider));
		this.provider.selectedRecordType = this.recordTypeId; 
        this.dispatchEvent(new CustomEvent('selectedprovider'));
        this.showBaForm = true; 
    }

	@api
    handleCloseBAForm() {
        this.showBaForm = false;
    }

	handleProviderSelected(){
        this.dispatchEvent(new CustomEvent('close'));
	}

    // handleShowToast(variant,title,message){
	// 	const event = new ShowToastEvent({
	// 		variant: variant,
	// 		title: title,
	// 		message: message,
	// 	});
	// 	this.dispatchEvent(event);
	// }

	handleStateSelected(event){
		this.state = event.target.value;
	}

	handleNpiSelected(event){
		this.number = event.target.value;
	}

	handleFirstNameSelected(event){
		this.firstName = event.target.value;
	}

	handleLastNameSelected(event){
		this.lastName = event.target.value;
	}

	checkValidForm() {
		if ((this.number.length > 0) || (this.firstName.length > 0 && this.lastName.length > 0)) {
			return true;
		} 
		return false;
	}

	handleCitySelected(event){
		this.city = event.target.value;
	}

	handleProviderSaved(event){
		this.dispatchEvent(new CustomEvent('providersaved', { detail: event.detail }));
	}

	handleSearchOnEnterPress(event){
		if(event.which === this.KEY_ENTER){
			this.onSubmitProvider();
		} 
	}

	// handleSimulateNextButton(){
	// 	this.dispatchEvent(new CustomEvent('enterpress'));
	// }

	setNpiMap(npiList) {
    	var newNpiMap = this.npiMap;
    	var npi;
    	for(npi in npiList) {
    		var obj = npiList[npi];
    		var npiNum = obj['npi'].toString();
    		var providerInfo = obj;
    		newNpiMap[npiNum] = providerInfo;
    	}
    	this.npiMap = newNpiMap;
    }

    showNotification(variant, title, message) {
        const customToast = this.template.querySelector('c-ct-custom-toast');
        if (customToast) {
            customToast.showCustomNotice(title, message, variant);
        }
    }
}