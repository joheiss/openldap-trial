# start docker container
docker compose up -d

# access the LDAP container's shell
docker exec -it ldap /bin/bash

# Create OU (organization Units). 
ldapadd -x -w password -D "cn=admin,dc=jovisco,dc=com" << EOF
# LDIF file to add organizational unit "ou=devops" under "dc=jovisco,dc=com"
dn: ou=devops,dc=jovisco,dc=com
objectClass: organizationalUnit
ou: devops

# LDIF file to add organizational unit "ou=appdev" under "dc=jovisco,dc=com"
dn: ou=appdev,dc=jovisco,dc=com
objectClass: organizationalUnit
ou: appdev
EOF

# Create User accounts.
ldapadd -x -w password -D "cn=admin,dc=jovisco,dc=com" << EOF
# LDIF file to Create user "amrutha" in "ou=appdev" under "dc=jovisco,dc=com"
dn: cn=joheiss,ou=devops,dc=jovisco,dc=com
objectClass: person
cn: joheiss
sn: Heiss
# uid: joheiss
# givenName: Josef
userPassword: Password@123

# LDIF file to Create user "charlie" in "ou=appdev" under "dc=jovisco,dc=com"
dn: cn=charlie,ou=appdev,dc=jovisco,dc=com
objectClass: inetOrgPerson
cn: charlie
sn: Charlie
uid: charlie
givenName: Carlos
userPassword: Charlie@123#

# LDIF file to Create user "amit" in "ou=appdev" under "dc=jovisco,dc=com"
dn: cn=amit,ou=appdev,dc=jovisco,dc=com
objectClass: inetOrgPerson
cn: amit
sn: Amit
uid: amit
givenname: Rama
userPassword: Amit@123
EOF

# Create Groups
ldapadd -x -w password -D "cn=admin,dc=jovisco,dc=com" << EOF
# Group: appdev-team
dn: cn=appdev-team,dc=jovisco,dc=com
objectClass: top
objectClass: groupOfNames
cn: appdev-team
description: App Development Team
member: cn=joheiss,ou=devops,dc=jovisco,dc=com
member: cn=charlie,ou=appdev,dc=jovisco,dc=com

# Group: devops-team
dn: cn=devops-team,dc=jovisco,dc=com
objectClass: top
objectClass: groupOfNames
cn: devops-team
description: DevOps Team
member: cn=joheiss,ou=devops,dc=jovisco,dc=com
member: cn=amit,ou=appdev,dc=jovisco,dc=com
EOF

# Modify and apply MemberOf attribute to Users in Groups.
ldapadd -x -w password -D "cn=admin,dc=jovisco,dc=com" << EOF
dn: cn=joheiss,ou=devops,dc=jovisco,dc=com
changetype: modify
add: memberOf
memberOf: cn=devops-team,dc=jovisco,dc=com

dn: cn=amit,ou=appdev,dc=jovisco,dc=com
changetype: modify
add: memberOf
memberOf: cn=appdev-team,dc=jovisco,dc=com

dn: cn=charlie,ou=appdev,dc=jovisco,dc=com
changetype: modify
add: memberOf
memberOf: cn=devops-team,dc=jovisco,dc=com
EOF

# Search for users with default admin 
ldapsearch -x -b dc=jovisco,dc=com -D "cn=admin,dc=jovisco,dc=com" -w password -s sub "objectclass=*"

# Check oclAccess permission.
ldapsearch -Y EXTERNAL -Q -H ldapi:/// -LLL -o ldif-wrap=no -b cn=config '(objectClass=olcDatabaseConfig)' olcAccess

# Modification to grant read access to the user "joheiss"
ldapmodify -H ldapi:/// -Y EXTERNAL << EOF
dn: olcDatabase={1}mdb,cn=config
changetype: modify
add: olcAccess
olcAccess: {2}to * by dn="cn=joheiss,ou=devops,dc=jovisco,dc=com" read
EOF

# Search for particular user or attributes like cn,sn,groupOfNames and memberOf with Created LDAP admin
ldapsearch -x -D "cn=joheiss,ou=devops,dc=jovisco,dc=com" -w Password@123 -b "dc=jovisco,dc=com"

