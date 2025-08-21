trigger CapitalizeLastNameTrigger on Contact (before insert) {
    for (Contact con : Trigger.new) {
        if (con.LastName != null) {
            con.LastName = con.LastName.toUpperCase();
        }
    }
}