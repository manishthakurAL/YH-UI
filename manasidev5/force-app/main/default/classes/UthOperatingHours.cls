public with sharing class UthOperatingHours {
    
    public static OperatingHours build(string name){
        return new OperatingHours(name=name);
    }

    public static OperatingHours create(string name){
        OperatingHours opRec = build(name);
        insert opRec;
        return opRec;
    }
}