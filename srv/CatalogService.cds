using {
    vikas.db.master,
    vikas.db.transaction
} from '../db/dataModel';

service CatalogService @(
    path    : 'CatalogService',
    requires: 'authenticated-user'
) {
    //@readonly
    entity EmployeeSet @(restrict: [
        {
            grant: ['READ'],
            to   : 'Display',
            where: 'bankName = $user.ReferenceAttribute'
        },
        {
            grant: [
                'WRITE',
                'DELETE'
            ],
            to   : 'Edit'
        }
    ])                          as projection on master.employees;

    entity ProductSet           as projection on master.product;
    entity BusinessPartner      as projection on master.businesspartner;
    entity AddressSet           as projection on master.address;
    entity StatusCodeSet        as projection on master.StatusCode;

    entity PurchaseOrderSet @(
        odata.draft.enabled         : true,
        Common.DefaultValuesFunction: 'getDefaultOrderData',
        odata.draft.bypass          : true,
    )                           as
        projection on transaction.purchaseorder {
            *,
            case
                when OVERALL.STATUS = 'A'
                     then cast(
                              3 as Integer
                          )
                when OVERALL.STATUS = 'D'
                     then cast(
                              3 as Integer
                          )
                when OVERALL.STATUS = 'X'
                     then cast(
                              1 as Integer
                          )
                when OVERALL.STATUS = 'P'
                     then cast(
                              2 as Integer
                          )
                when OVERALL.STATUS = 'N'
                     then cast(
                              2 as Integer
                          )
                else cast(
                         0 as Integer
                     )
            end as Superman : Integer

        }
        //Instance bound action, when we call this action as a caller we must pass PK
        //We will receive the PK as an input automatically
        actions {
            //The annotation side effect will inform fiori that there is a change in backend data for
            //GROSS_AMOUNT, hence once the boost action is triggered, kindly laod the amount from backend
            @Common: {SideEffects: {
                $Type           : 'Common.SideEffectsType',
                TargetProperties: ['in/GROSS_AMOUNT', ],
            }, }
            action boost() returns PurchaseOrderSet;
        };

    entity PurchaseOrderItemSet as projection on transaction.poitems;

    function getDefaultOrderData()         returns PurchaseOrderSet;

    //Non instance bound function - get top 3 most expensive PO

    function mostExpensivePO(top: Integer) returns many PurchaseOrderSet;
}

annotate CatalogService with @mcp @odata;
