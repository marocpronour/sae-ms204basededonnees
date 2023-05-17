/*==============================================================*/
/* Nom de SGBD :  ORACLE Version 11g                            */
/* Date de création :  17/05/2023 23:56:47                      */
/*==============================================================*/


drop table EVENEMENT cascade constraints;

drop table PARTICIPANT cascade constraints;

drop table RESERVATION cascade constraints;

drop table SITE cascade constraints;

drop table TERRITOIRE cascade constraints;

drop table THEME cascade constraints;

/*==============================================================*/
/* Table : EVENEMENT                                            */
/*==============================================================*/
create table EVENEMENT 
(
   cdSite               INTEGER              not null,
   numEv                INTEGER              not null,
   dateDebEv            DATE                 not null,
   dateFinEv            DATE                 not null,
   nbPlaces             INTEGER              not null
      constraint CKC_NBPLACES_EVENEMEN check (nbPlaces >= 20 and nbPlaces in (<Val0>)),
   tarif                NUMBER(10,2)         not null,
   constraint PK_EVENEMENT primary key (cdSite, numEv)
);

/*==============================================================*/
/* Table : PARTICIPANT                                          */
/*==============================================================*/
create table PARTICIPANT 
(
   cdPers               INTEGER              not null,
   nomPers              VARCHAR2(255)        not null,
   prenomPers           VARCHAR2(255)        not null,
   adrPers              VARCHAR2(255)        not null,
   cpPers               CHAR(5)              not null,
   villePers            VARCHAR2(255)        not null,
   telPers              VARCHAR2(255)        not null,
   tpPers               CHAR(1)              not null
      constraint CKC_TPPERS_PARTICIP check (tpPers in ('P','C','E')),
   constraint PK_PARTICIPANT primary key (cdPers)
);

/*==============================================================*/
/* Table : RESERVATION                                          */
/*==============================================================*/
create table RESERVATION 
(
   cdPers               INTEGER              not null,
   cdSite               INTEGER              not null,
   numEv                INTEGER              not null,
   dateResa             DATE                 not null,
   nbPIResa             INTEGER              not null,
   modeReglt            VARCHAR2(255)        not null
      constraint CKC_MODEREGLT_RESERVAT check (modeReglt between '1' and '3'),
   constraint PK_RESERVATION primary key (cdSite, cdPers, numEv, dateResa)
);

/*==============================================================*/
/* Table : SITE                                                 */
/*==============================================================*/
create table SITE 
(
   cdSite               INTEGER              not null,
   cdTerr               INTEGER,
   cdTheme              INTEGER,
   nomSite              VARCHAR2(255)        not null,
   tpSite               VARCHAR2(255)        not null,
   adrSite              VARCHAR2(255)        not null,
   cpSite               CHAR(5)              not null,
   villeSite            VARCHAR2(255)        not null,
   emailSite            VARCHAR2(255),
   telSite              CHAR(10)             not null,
   siteweb              VARCHAR2(255),
   constraint PK_SITE primary key (cdSite)
);

/*==============================================================*/
/* Table : TERRITOIRE                                           */
/*==============================================================*/
create table TERRITOIRE 
(
   cdTerr               INTEGER              not null,
   nomTerr              VARCHAR2(255)        not null,
   constraint PK_TERRITOIRE primary key (cdTerr)
);

/*==============================================================*/
/* Table : THEME                                                */
/*==============================================================*/
create table THEME 
(
   cdTheme              INTEGER              not null,
   libThme              VARCHAR2(255)        not null,
   constraint PK_THEME primary key (cdTheme)
);

alter table EVENEMENT
   add constraint FK_EVENEMEN_ASSOCIATI_SITE foreign key (cdSite)
      references SITE (cdSite);

alter table RESERVATION
   add constraint FK_RESERVAT_ASSOCIATI_PARTICIP foreign key (cdPers)
      references PARTICIPANT (cdPers);

alter table RESERVATION
   add constraint FK_RESERVAT_ASSOCIATI_EVENEMEN foreign key (cdSite, numEv)
      references EVENEMENT (cdSite, numEv);

alter table SITE
   add constraint FK_SITE_ASSOCIATI_THEME foreign key (cdTheme)
      references THEME (cdTheme);

alter table SITE
   add constraint FK_SITE_ASSOCIATI_TERRITOI foreign key (cdTerr)
      references TERRITOIRE (cdTerr);

