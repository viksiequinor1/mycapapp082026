// type ppols / include program in abap
using {vikas.common} from './common';
using {
    cuid,
    Currency,
    Country
} from '@sap/cds/common';
using {Attachments} from '@cap-js/attachments';

// Unique name for project
namespace vikas.db;

//My Own Data type
//type Guid : String(32);


//grouping of data of different type
context master {
    //vikas_db_master_businesspartner
    entity businesspartner {
        key NODE_KEY      : common.Guid @title: '{i18n>PARTNER_KEY}';
            BP_ROLE       : String(2);
            EMAIL_ADDRESS : String(125);
            PHONE_NUMBER  : String(32);
            FAX_NUMBER    : String(32);
            WEB_ADDRESS   : String(44);
            COMPANY_NAME  : String(250) @title: '{i18n>COMPANY_NAME}';
            BP_ID         : String(32);
            //Foreign key relationship
            ADDRESS_GUID  : Association to one address;
    }

    entity address {
        key NODE_KEY        : common.Guid; //String(32);
            CITY            : String(44) @title: '{i18n>CITY}';
            POSTAL_CODE     : String(8);
            STREET          : String(44);
            BUILDING        : String(128);
            COUNTRY         : String(44) @title: '{i18n>COUNTRY}';
            ADDRESS_TYPE    : String(44);
            VAL_START_DATE  : Date;
            VAL_END_DATE    : Date;
            LATITUDE        : Decimal;
            LONGITUDE       : Decimal;
            //we can also have the backward relationship - not mandatory
            //$self is a predicate provided nby CAPM to refer to current table PK
            businesspartner : Association to one businesspartner
                                  on businesspartner.ADDRESS_GUID = $self; //NODE_KEY;

    }

    entity employees : cuid {
        // key NODE_KEY      : common.Guid;
        //ID            : String(256);
        nameFirst     : String(256);
        nameMiddle    : String(256);
        nameLast      : String(256);
        nameInitials  : String(40);
        sex           : common.gender;
        language      : String(1);
        phoneNumber   : common.PhoneNumber;
        email         : common.Email;
        loginName     : String(12);
        Currency      : Currency;
        salaryAmount  : common.AmountT; //Semantic.amount.currencyCode : 'currency_code'
        accountNumber : String(40);
        bankId        : String(40);
        bankName      : String(64);
        country       : Country; //String(3);

    }

    entity product {
        key NODE_KEY       : common.Guid           @title                        : '{i18n>PORDUCT_KEY}';
            PRODUCT_ID     : String(28);
            TYPE_CODE      : String(2);
            CATEGORY       : String(32);
            //CAPM will automatically crate a text table with this field by  using localized key word
            DESCRIPTION    : localized String(255) @title                        : '{i18n>PROD_NAME}';
            SUPPLIER_GUID  : Association to one businesspartner;
            TAX_TARIF_CODE : Integer;
            MEASURE_UNIT   : String(2);
            WEIGHT_MEASURE : Decimal(5, 2)         @(semantic.quantity.unit      : 'WEIGHT_UNIT');
            WEIGHT_UNIT    : String(2);
            CURRENCY       : Currency;
            PRICE          : Decimal(15, 2)        @(semantic.amount.currencyCode: 'CURRENCY_CODE');
            WIDTH          : Decimal(5, 2)         @(semantic.quantity.unit      : 'DIM_UNIT');
            DEPTH          : Decimal(5, 2)         @(semantic.quantity.unit      : 'DIM_UNIT');
            HEIGHT         : Decimal(5, 2)         @(semantic.quantity.unit      : 'DIM_UNIT');
            DIM_UNIT       : String(2);

    }

    entity StatusCode {
        key STATUS : String(1);
            text   : String(10);
    }
}

context transaction {

    entity purchaseorder : common.amount, cuid {
        //key NODE_KEY         : common.Guid                               @title: '{i18n>PO_KEY}';
        PO_ID            : String(32)                                @title: '{i18n>PO_ID}';
        PARTNER_GUID     : Association to one master.businesspartner @title: '{i18n>PARTNER_KEY}';
        LIFECYCLE_STATUS : String(1)                                 @title: '{i18n>STATUS}';
        OVERALL          : Association to one master.StatusCode      @title: '{i18n>STATUS}'; //common.Guid @title:
        NOTE             : String(255)                               @title: '{i18n>NOTE}';
        Items            : Composition of many poitems //Association to
                               on Items.PARENT_KEY = $self
                                                                     @title: '{i18n>PO_ITEM_KEY}';
        attachments      : Composition of many Attachments;
    }

    entity poitems : common.amount, cuid {
        //key NODE_KEY     : common.Guid                       @title: '{i18n>PO_ITEM_KEY}';
        PARENT_KEY   : Association to one purchaseorder  @title: '{i18n>PO_KEY}';
        PO_ITEM_POS  : Integer                           @title: '{i18n>PO_ITEM_POS}';
        PRODUCT_GUID : Association to one master.product @title: '{i18n>PORDUCT_KEY}';

    }

}