/**
 * @date 14.03.2023
 */
public with sharing class Constants {
    /**
     * Singletons for inner classes
     */

    public static ProfileSObject Profile {
        get {
            return Profile == null ? (Profile = new ProfileSObject()) : Profile;
        }
        private set;
    }

    public static OpportunitySObject Opportunity {
        get {
            return Opportunity == null ? (Opportunity = new OpportunitySObject()) : Opportunity;
        }
        private set;
    }

    /**
     * SObject inner classes
     */

    public inherited sharing class ProfileSObject {
        public final String NAME_SYSTEM_ADMINISTRATOR = 'System Administrator';
        public final String NAME_MARKETING = 'Marketing';
        public final String NAME_TERRITORY_MANAGER = 'Territory Manager';
    }

    public inherited sharing class OpportunitySObject {
        public final String STAGE_EARN_THE_RIGHT = 'Earn the Right';
        public final String STAGE_UNDERSTAND_THE_OPPORTUNITY = 'Understand the Opportunity';
        public final String STAGE_ESTABLISH_THE_SCA_RISK = 'Establish the SCA Risk';
        public final String STAGE_PRESCRIBE_LIFEVEST = 'Prescribe LifeVest';
    }
}