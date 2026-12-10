trigger ServiceAppointmentTrigger on ServiceAppointment (
    before insert, before update, after update
) {
    new MetadataTriggerHandler().run();
}