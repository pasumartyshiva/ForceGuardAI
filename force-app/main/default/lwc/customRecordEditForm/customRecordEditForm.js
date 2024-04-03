import {api, LightningElement, track} from 'lwc';
import createSObject from "@salesforce/apex/NewContactFromNPIController.createSObject";
import getLayoutMarkup from "@salesforce/apex/NewContactFromNPIController.getLayoutMarkup";
import {CtNotification} from 'c/ctUtil';

export default class CustomRecordEditForm extends LightningElement {

    @api objectApiName;
    @api recordId;
    @api recordTypeId;
    @api layoutNamesByRecordTypeIds;
    @track sections = [];

    connectedCallback() {
        this.retrieveLayoutMarkup()
    }

    retrieveLayoutMarkup() {
        let layoutNamesByRecordTypeIds = JSON.parse(JSON.stringify(this.layoutNamesByRecordTypeIds))
        let layoutName = layoutNamesByRecordTypeIds[this.recordTypeId];

        getLayoutMarkup({
            layout: layoutName
        })
            .then(response => {
                let fieldWrappers = JSON.parse(JSON.stringify(response))['fieldWrappers'];
                let markup = JSON.parse(JSON.stringify(response))['markup'];
                this.generateSectionsMarkup(JSON.parse(fieldWrappers), JSON.parse(markup));
            });
    }

    generateSectionsMarkup(fieldWrappersByApiNames, markup) {
        let sectionsMarkup = [];

        for (let k = 0; k < markup.length; k++) {
            let section = markup[k];
            let sectionMarkup = {
                label: section.label,
                isLabelHidden: section.isLabelHidden,
                rows: []
            }
            let maxRows = 0;
            for (let i = 0; i < section.fieldApiNamesByColumn.length; i++) {
                if (!maxRows || maxRows < section.fieldApiNamesByColumn[i].length) {
                    maxRows = section.fieldApiNamesByColumn[i].length;
                }
            }
            let rows = [];
            for (let i = 0; i < maxRows; i++) {
                rows.push({
                    rowNumber: i + 1,
                    fields: []
                });
            }

            for (let i = 0; i < section.fieldApiNamesByColumn.length; i++) {
                for (let j = 0; j < maxRows; j++) {
                    let fieldApiName = section.fieldApiNamesByColumn[i][j];
                    let fieldDescribe = this.generateFieldDescribe(fieldWrappersByApiNames, fieldApiName);
                    rows[j].fields.push(fieldDescribe);
                }
            }
            sectionMarkup.rows = rows;
            sectionsMarkup.push(sectionMarkup);
        }
        this.sections = sectionsMarkup;
    }

    generateFieldDescribe(fieldWrappersByApiNames, fieldApiName) {
        if (!fieldApiName || !fieldWrappersByApiNames[fieldApiName]) {
            return {isVisible: false};
        }
        let field = fieldWrappersByApiNames[fieldApiName];
        field.isVisible = true;
        if (field.isComposedField && field.childFields && field.childFields.length) {
            field.childFieldDescribes = [];
            for (let i = 0; i < field.childFields.length; i++) {
                let childField = this.generateFieldDescribe(fieldWrappersByApiNames, field.childFields[i]);
                field.childFieldDescribes.push(childField);
            }
        }
        return field;
    }

    onFieldChange(event) {
        let apiName = event.detail.apiName;
        let value = event.detail.value;

        let sections = JSON.parse(JSON.stringify(this.sections));
        sections.forEach(function (section) {
            section.rows.forEach(function (row) {
                row.fields.forEach(function (field) {
                    if (apiName === field.apiName) {
                        field.value = value;
                    } else if (field.isComposedField && field.childFieldDescribes && field.childFieldDescribes.length) {
                        field.childFieldDescribes.forEach(function (childField) {
                            if (apiName === childField.apiName) {
                                childField.value = value;
                            }
                        });
                    }
                })
            })
        });
        this.sections = sections;
    }

    handleCancel() {
        const cancelEvent = new CustomEvent('cancel', {});
        this.dispatchEvent(cancelEvent);
    }

    handleSave() {
        let fieldValuesByFieldApiNames = this.generateFieldValuesByFieldApiNames();
        console.log(fieldValuesByFieldApiNames);

        createSObject({
            recordTypeId: this.recordTypeId,
            sObjData: JSON.stringify(fieldValuesByFieldApiNames)
        })
            .then(response => {
                if (response.isSuccess) {
                    this.showNotification('', response.resultMsg, CtNotification.TYPE.success);
                    this.dispatchSuccessEvent({id: response.result});
                } else if (response.resultMsg) {
                    this.showNotification('', response.resultMsg, CtNotification.TYPE.error);
                    if (response.result && response.result.duplicateIds) {
                        this.dispatchErrorEvent(
                            {duplicateIds: response.result.duplicateIds}
                        );
                    }
                }
            }).catch(error => {
                if (error?.body?.pageErrors?.length) {
                    this.showNotification('', error.body.pageErrors[0].message, CtNotification.TYPE.error);
                    this.dispatchErrorEvent(error.body.pageErrors[0].statusCode);
                } else {
                    this.showNotification('', error.statusText, CtNotification.TYPE.error);
                }
        });
    }

    generateFieldValuesByFieldApiNames() {
        let fieldValuesByFieldApiNames = {};
        let sections = JSON.parse(JSON.stringify(this.sections));
        sections.forEach(function (section) {
            section.rows.forEach(function (row) {
                row.fields.forEach(function (field) {
                    let fieldObj = JSON.parse(JSON.stringify(field));
                    if (fieldObj.isVisible && fieldObj.value) {
                        fieldValuesByFieldApiNames[fieldObj.apiName] = fieldObj.value;
                    } else if (field.isComposedField && field.childFieldDescribes && field.childFieldDescribes.length) {
                        field.childFieldDescribes.forEach(function (childField) {
                            if (childField.isVisible && childField.value) {
                                fieldValuesByFieldApiNames[childField.apiName] = childField.value;
                            }
                        });
                    }
                })
            })
        });
        return fieldValuesByFieldApiNames;
    }

    showNotification(title, message, variant) {
        const customToast = this.template.querySelector('c-ct-custom-toast');
        if (customToast) {
            customToast.showCustomNotice(title, message, variant);
        }
    }

    hideNotification() {
        const customToast = this.template.querySelector('c-ct-custom-toast');
        if (customToast) {
            customToast.closeToast();
        }
    }

    dispatchSuccessEvent(detail) {
        const successEvent = new CustomEvent('success', {
            detail: detail
        });
        this.dispatchEvent(successEvent);

    }

    dispatchErrorEvent(detail) {
        const errorEvent = new CustomEvent('error', {
            detail: detail
        });
        this.dispatchEvent(errorEvent);

    }
}