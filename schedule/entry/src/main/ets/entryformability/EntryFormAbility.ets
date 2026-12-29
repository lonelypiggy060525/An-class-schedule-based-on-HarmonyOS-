import { FormExtensionAbility, formBindingData, formInfo, formProvider } from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';
import { FormUpdateService } from '../service/FormUpdateService';

const TAG: string = 'EntryFormAbility';

export default class EntryFormAbility extends FormExtensionAbility {

  onAddForm(want: Want): formBindingData.FormBindingData {
    let formId: string = '';
    if (want.parameters) {
      const id = want.parameters[formInfo.FormParam.IDENTITY_KEY];
      if (id !== undefined) {
        formId = id.toString();
      }
    }
    if (formId.length > 0) {
      FormUpdateService.addFormId(this.context, formId);
    }
    console.info(`[FormUpdate] onAddForm id=${formId}`);
    const data = FormUpdateService.buildWidgetData(this.context);
    return formBindingData.createFormBindingData(data);
  }

  onCastToNormalForm(formId: string): void {
    FormUpdateService.addFormId(this.context, formId);
    this.pushData(formId);
  }

  onUpdateForm(formId: string): void {
    console.info(`[FormUpdate] onUpdateForm id=${formId}`);
    FormUpdateService.addFormId(this.context, formId);
    this.pushData(formId);
  }

  onFormEvent(formId: string, message: string): void {
    FormUpdateService.addFormId(this.context, formId);
    this.pushData(formId);
  }

  onRemoveForm(formId: string): void {
    FormUpdateService.removeFormId(this.context, formId);
  }

  onAcquireFormState(want: Want): formInfo.FormState {
    return formInfo.FormState.READY;
  }

  pushData(formId: string): void {
    const data = FormUpdateService.buildWidgetData(this.context);
    const formData = formBindingData.createFormBindingData(data);
    formProvider.updateForm(formId, formData).catch((err: Error) => {
      console.error(`${TAG} updateForm ${formId} failed: ${err.message}`);
    });
  }
}