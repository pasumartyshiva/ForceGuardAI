/**
 * This class provides an invocable method for AES encryption.
 */
public class InvocableLegacyAESEncrypt {
    
    /**
     * This method encrypts a list of strings using AES encryption.
     *
     * @param strings The list of strings to be encrypted.
     * @return A list of encrypted strings.
     */
    @InvocableMethod(label='AES Encrypt')
    public static List<String> aesEncrypt(List<String> strings) {
        List<String> encryptedStrings = new List<String>();
        for (String s : strings) {
            encryptedStrings.add(EncodingUtil.urlEncode(LegacyDataCalloutService.encryptData(s), 'UTF-8'));
        }
        return encryptedStrings;
    } 
}