codeunit 95101 "Doc. Attachment Mgmt. GDrive"
{
    // This codeunit overrides the standard Document Attachment Management functionality
    // to use Google Drive instead of storing files in the tenant media
    permissions = tabledata "Company Information" = RIMD,
                  tabledata "Document Attachment" = RIMD,
                  tabledata "Google Drive Folder Mapping" = RIMD,
                  tabledata "Incoming Document" = R,
                  tabledata "Incoming Document Attachment" = RIMD;

    var
        GoogleDriveManager: Codeunit "Google Drive Manager";
        OneDriveManager: Codeunit "OneDrive Manager";
        DropBoxManager: Codeunit "DropBox Manager";
        StrapiManager: Codeunit "Strapi Manager";
        SharePointManager: Codeunit "SharePoint Manager";
        CompanyInfo: Record "Company Information";
        MisisinDocActchPermision: Label 'Error: Permission to modify the Document Attachment record is missing';
        ErrRecordNotFound: Label 'Record not found for Table ID %1, No. %2.', Comment = '%1=Table ID, %2=No.';
        ErrTableNotSupported: Label 'Table ID %1 is not supported for attachments.', Comment = '%1=Table ID';
        ErrFileNameEmpty: Label 'File name is required.';
        ErrUploadContextEmpty: Label 'The source record for the attachment could not be determined.';
        ErrUploadJsonInvalid: Label 'The uploaded file data is invalid.';
        EmptyContentErr: Label 'The document has no content (empty Base64).';
        NoConnectionErr: Label 'Cannot connect to %1/api/session. Check HttpClient for the extension and that the BC server can reach documentos.malla.es.';
        HttpErr: Label 'HTTP %1: %2';
        NotJsonErr: Label 'Response is not JSON: %1';
        MissingKeyErr: Label 'Missing %1: %2';
        CouldNotOpenExpandedLbl: Label 'The expanded viewer could not be opened. %1';

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Attachment Mgmt", OnAfterTableHasNumberFieldPrimaryKey, '', false, false)]
    local procedure OnAfterTableHasNumberFieldPrimaryKey(TableNo: Integer; var Result: Boolean; var FieldNo: Integer)
    begin
        Case TableNo of
            Database::"Bank Account",
            Database::"G/L Account",
            Database::Contact:
                begin
                    FieldNo := 1;
                    Result := true;
                end;
            Database::"Sales Shipment Header",
            Database::"Purch. Rcpt. Header":
                begin
                    FieldNo := 3;
                    Result := true;
                end;
        end;
    end;



    [EventSubscriber(ObjectType::Table, Database::"Document Attachment", OnInsertAttachmentOnBeforeImportStream, '', false, false)]
    local procedure OnInsertAttachmentOnBeforeImportStream(var DocumentAttachment: Record "Document Attachment"; DocInStream: InStream; FileName: Text; var IsHandled: Boolean)
    var
        FolderMapping: Record "Google Drive Folder Mapping";
        Folder: Text;
        SubFolder: Text;
        Path: Text;
        Fecha: Date;
        SalesHeader: Record "Sales Header";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        PurchaseHeader: Record "Purchase Header";
        PurchaseInvoiceHeader: Record "Purch. Inv. Header";
        PurchaseCrMemoHeader: Record "Purch. Cr. Memo Hdr.";
        SalesShipmentHeader: Record "Sales Shipment Header";
        PurcchaseRcptHeader: Record "Purch. Rcpt. Header";

    begin
        Fecha := 0D;
        case DocumentAttachment."Table ID" of
            Database::"Sales Header":
                begin
                    If SalesHeader.Get(DocumentAttachment."Document Type", DocumentAttachment."No.") then
                        Fecha := SalesHeader."Document Date";
                end;
            Database::"Sales Invoice Header":
                begin
                    If SalesInvoiceHeader.Get(DocumentAttachment."No.") then
                        Fecha := SalesInvoiceHeader."Document Date";
                end;
            Database::"Sales Cr.Memo Header":
                begin
                    If SalesCrMemoHeader.Get(DocumentAttachment."No.") then
                        Fecha := SalesCrMemoHeader."Document Date";
                end;
            Database::"Purchase Header":
                begin
                    If PurchaseHeader.Get(DocumentAttachment."Document Type", DocumentAttachment."No.") then
                        Fecha := PurchaseHeader."Document Date";
                end;
            Database::"Purch. Inv. Header":
                begin
                    If PurchaseInvoiceHeader.Get(DocumentAttachment."No.") then
                        Fecha := PurchaseInvoiceHeader."Document Date";
                end;
            Database::"Purch. Cr. Memo Hdr.":
                begin
                    If PurchaseCrMemoHeader.Get(DocumentAttachment."No.") then
                        Fecha := PurchaseCrMemoHeader."Document Date";
                end;
            Database::"Purch. Rcpt. Header":
                begin
                    If PurcchaseRcptHeader.Get(DocumentAttachment."No.") then
                        Fecha := PurcchaseRcptHeader."Document Date";
                end;
            Database::"Sales Shipment Header":
                begin
                    If SalesShipmentHeader.Get(DocumentAttachment."No.") then
                        Fecha := SalesShipmentHeader."Document Date";
                end;

        end;
        CompanyInfo.Get();
        if CompanyInfo."Data Storage Provider" = CompanyInfo."Data Storage Provider"::Local then exit;
        case CompanyInfo."Data Storage Provider" of
            CompanyInfo."Data Storage Provider"::"Google Drive":
                begin
                    DocumentAttachment."Store in Google Drive" := true;
                    FolderMapping.SetRange("Table ID", DocumentAttachment."Table ID");
                    if FolderMapping.FindFirst() Then Folder := FolderMapping."Default Folder ID";
                    SubFolder := FolderMapping.CreateSubfolderPath(DocumentAttachment."Table ID", DocumentAttachment."No.", Fecha, CompanyInfo."Data Storage Provider");
                    IF SubFolder <> '' then
                        Folder := GoogleDriveManager.CreateFolderStructure(Folder, SubFolder);
                    DocumentAttachment."Google Drive ID" := GoogleDriveManager.UploadFileB64(Folder, DocInStream, DocumentAttachment."File Name", DocumentAttachment."File Extension");
                end;
            CompanyInfo."Data Storage Provider"::OneDrive:
                begin
                    Path := CompanyInfo."Root Folder" + '/';
                    DocumentAttachment."Store in OneDrive" := true;
                    FolderMapping.SetRange("Table ID", DocumentAttachment."Table ID");
                    if FolderMapping.FindFirst() Then begin
                        Folder := FolderMapping."Default Folder Id";
                        Path += FolderMapping."Default Folder Name" + '/';
                    end;
                    SubFolder := FolderMapping.CreateSubfolderPath(DocumentAttachment."Table ID", DocumentAttachment."No.", Fecha, CompanyInfo."Data Storage Provider");
                    IF SubFolder <> '' then begin
                        Folder := OneDriveManager.CreateFolderStructure(Folder, SubFolder);
                        Path += SubFolder + '/'
                    end;
                    DocumentAttachment."OneDrive ID" := OneDriveManager.UploadFileB64(Path, DocInStream, DocumentAttachment."File Name", DocumentAttachment."File Extension");
                end;
            CompanyInfo."Data Storage Provider"::DropBox:
                begin
                    DocumentAttachment."Store in DropBox" := true;
                    FolderMapping.SetRange("Table ID", DocumentAttachment."Table ID");
                    if FolderMapping.FindFirst() Then Folder := FolderMapping."Default Folder ID";
                    SubFolder := FolderMapping.CreateSubfolderPath(DocumentAttachment."Table ID", DocumentAttachment."No.", Fecha, CompanyInfo."Data Storage Provider");
                    IF SubFolder <> '' then
                        Folder := DropBoxManager.CreateFolderStructure(Folder, SubFolder);
                    DocumentAttachment."DropBox ID" := DropBoxManager.UploadFileB64(Folder, DocInStream, DocumentAttachment."File Name");
                end;
            CompanyInfo."Data Storage Provider"::Strapi:
                begin
                    DocumentAttachment."Store in Strapi" := true;
                    DocumentAttachment."Strapi ID" := StrapiManager.UploadFileB64(Folder, DocInStream, DocumentAttachment."File Name");
                end;
            CompanyInfo."Data Storage Provider"::SharePoint:
                begin
                    DocumentAttachment."Store in SharePoint" := true;
                    FolderMapping.SetRange("Table ID", DocumentAttachment."Table ID");
                    if FolderMapping.FindFirst() Then begin
                        Folder := FolderMapping."Default Folder Id";
                        Path += FolderMapping."Default Folder Name" + '/';
                    end;
                    SubFolder := FolderMapping.CreateSubfolderPath(DocumentAttachment."Table ID", DocumentAttachment."No.", 0D, CompanyInfo."Data Storage Provider");
                    IF SubFolder <> '' then begin
                        Folder := SharePointManager.CreateFolderStructure(Folder, SubFolder);
                        Path += SubFolder + '/'
                    end;


                    DocumentAttachment."SharePoint ID" := SharePointManager.UploadFileB64(Path, DocInStream, DocumentAttachment."File Name", DocumentAttachment."File Extension");
                end;
        end;
        IsHandled := true;

    end;

    /// <summary>
    /// Sube un adjunto existente (con contenido en Document Reference ID) al proveedor configurado (Google Drive, OneDrive, etc.).
    /// Exportar el stream desde Document Reference ID antes de llamar. Tras subir, actualiza el registro y opcionalmente limpia el blob.
    /// </summary>
    procedure UploadExistingAttachmentToCloud(var DocumentAttachment: Record "Document Attachment"; DocInStream: InStream; var IdDrive: Text): Boolean
    var
        FolderMapping: Record "Google Drive Folder Mapping";
        Folder: Text;
        SubFolder: Text;
        Path: Text;
        Fecha: Date;
    begin
        CompanyInfo.Get();
        if CompanyInfo."Data Storage Provider" = CompanyInfo."Data Storage Provider"::Local then
            exit(false);
        Fecha := GetDocumentDate(DocumentAttachment);
        case CompanyInfo."Data Storage Provider" of
            CompanyInfo."Data Storage Provider"::"Google Drive":
                begin
                    DocumentAttachment."Store in Google Drive" := true;
                    FolderMapping.SetRange("Table ID", DocumentAttachment."Table ID");
                    if FolderMapping.FindFirst() then
                        Folder := FolderMapping."Default Folder ID";
                    SubFolder := FolderMapping.CreateSubfolderPath(DocumentAttachment."Table ID", DocumentAttachment."No.", Fecha, CompanyInfo."Data Storage Provider");
                    if SubFolder <> '' then
                        Folder := GoogleDriveManager.CreateFolderStructure(Folder, SubFolder);
                    DocumentAttachment."Google Drive ID" := GoogleDriveManager.UploadFileB64(Folder, DocInStream, DocumentAttachment."File Name", DocumentAttachment."File Extension");
                    IdDrive := DocumentAttachment."Google Drive ID";
                end;
            CompanyInfo."Data Storage Provider"::OneDrive:
                begin
                    Path := CompanyInfo."Root Folder" + '/';
                    DocumentAttachment."Store in OneDrive" := true;
                    FolderMapping.SetRange("Table ID", DocumentAttachment."Table ID");
                    if FolderMapping.FindFirst() then begin
                        Folder := FolderMapping."Default Folder Id";
                        Path += FolderMapping."Default Folder Name" + '/';
                    end;
                    SubFolder := FolderMapping.CreateSubfolderPath(DocumentAttachment."Table ID", DocumentAttachment."No.", Fecha, CompanyInfo."Data Storage Provider");
                    if SubFolder <> '' then begin
                        Folder := OneDriveManager.CreateFolderStructure(Folder, SubFolder);
                        Path += SubFolder + '/'
                    end;
                    DocumentAttachment."OneDrive ID" := OneDriveManager.UploadFileB64(Path, DocInStream, DocumentAttachment."File Name", DocumentAttachment."File Extension");
                    IdDrive := DocumentAttachment."OneDrive ID";
                end;
            CompanyInfo."Data Storage Provider"::DropBox:
                begin
                    DocumentAttachment."Store in DropBox" := true;
                    FolderMapping.SetRange("Table ID", DocumentAttachment."Table ID");
                    if FolderMapping.FindFirst() then
                        Folder := FolderMapping."Default Folder ID";
                    SubFolder := FolderMapping.CreateSubfolderPath(DocumentAttachment."Table ID", DocumentAttachment."No.", Fecha, CompanyInfo."Data Storage Provider");
                    if SubFolder <> '' then
                        Folder := DropBoxManager.CreateFolderStructure(Folder, SubFolder);
                    DocumentAttachment."DropBox ID" := DropBoxManager.UploadFileB64(Folder, DocInStream, DocumentAttachment."File Name");
                    IdDrive := DocumentAttachment."DropBox ID";
                end;
            CompanyInfo."Data Storage Provider"::Strapi:
                begin
                    DocumentAttachment."Store in Strapi" := true;
                    DocumentAttachment."Strapi ID" := StrapiManager.UploadFileB64(Folder, DocInStream, DocumentAttachment."File Name");
                    IdDrive := DocumentAttachment."Strapi ID";
                end;
            CompanyInfo."Data Storage Provider"::SharePoint:
                begin
                    DocumentAttachment."Store in SharePoint" := true;
                    FolderMapping.SetRange("Table ID", DocumentAttachment."Table ID");
                    if FolderMapping.FindFirst() then begin
                        Folder := FolderMapping."Default Folder Id";
                        Path += FolderMapping."Default Folder Name" + '/';
                    end;
                    SubFolder := FolderMapping.CreateSubfolderPath(DocumentAttachment."Table ID", DocumentAttachment."No.", 0D, CompanyInfo."Data Storage Provider");
                    if SubFolder <> '' then begin
                        Folder := SharePointManager.CreateFolderStructure(Folder, SubFolder);
                        Path += SubFolder + '/'
                    end;
                    DocumentAttachment."SharePoint ID" := SharePointManager.UploadFileB64(Path, DocInStream, DocumentAttachment."File Name", DocumentAttachment."File Extension");
                    IdDrive := DocumentAttachment."SharePoint ID";
                end;
            else
                exit(false);
        end;
        Clear(DocumentAttachment."Document Reference ID");
        if not DocumentAttachment.WritePermission() then
            Error(MisisinDocActchPermision);
        DocumentAttachment.Modify(true);
        exit(true);
    end;

    local procedure GetDocumentDate(DocumentAttachment: Record "Document Attachment"): Date
    var
        SalesHeader: Record "Sales Header";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        PurchaseHeader: Record "Purchase Header";
        PurchaseInvoiceHeader: Record "Purch. Inv. Header";
        PurchaseCrMemoHeader: Record "Purch. Cr. Memo Hdr.";
        PurcchaseRcptHeader: Record "Purch. Rcpt. Header";
        SalesShipmentHeader: Record "Sales Shipment Header";
    begin
        case DocumentAttachment."Table ID" of
            Database::"Sales Header":
                if SalesHeader.Get(DocumentAttachment."Document Type", DocumentAttachment."No.") then
                    exit(SalesHeader."Document Date");
            Database::"Sales Invoice Header":
                if SalesInvoiceHeader.Get(DocumentAttachment."No.") then
                    exit(SalesInvoiceHeader."Document Date");
            Database::"Sales Cr.Memo Header":
                if SalesCrMemoHeader.Get(DocumentAttachment."No.") then
                    exit(SalesCrMemoHeader."Document Date");
            Database::"Purchase Header":
                if PurchaseHeader.Get(DocumentAttachment."Document Type", DocumentAttachment."No.") then
                    exit(PurchaseHeader."Document Date");
            Database::"Purch. Inv. Header":
                if PurchaseInvoiceHeader.Get(DocumentAttachment."No.") then
                    exit(PurchaseInvoiceHeader."Document Date");
            Database::"Purch. Cr. Memo Hdr.":
                if PurchaseCrMemoHeader.Get(DocumentAttachment."No.") then
                    exit(PurchaseCrMemoHeader."Document Date");
            Database::"Purch. Rcpt. Header":
                if PurcchaseRcptHeader.Get(DocumentAttachment."No.") then
                    exit(PurcchaseRcptHeader."Document Date");
            Database::"Sales Shipment Header":
                if SalesShipmentHeader.Get(DocumentAttachment."No.") then
                    exit(SalesShipmentHeader."Document Date");
        end;
        exit(0D);
    end;

    /// <summary>
    /// Crea registros Document Attachment desde los adjuntos de un Incoming Document,
    /// vinculados al documento relacionado (Related Record ID). Solo crea si no existe ya un
    /// Document Attachment con el mismo nombre de archivo para ese documento. Sube el contenido al almacenamiento configurado.
    /// </summary>
    procedure CreateDocumentAttachmentsFromIncomingDocument(var IncomingDocument: Record "Incoming Document"; var CountCreated: Integer; var CountSkipped: Integer): Boolean
    var
        IncomingDocAttachment: Record "Incoming Document Attachment";
        DocumentAttachment: Record "Document Attachment";
        RecRef: RecordRef;
        TempBlob: Codeunit "Temp Blob";
        DocInStream: InStream;
        DocOutStream: OutStream;
        TableId: Integer;
        No: Code[20];
        DocType: Integer;
        LineNo: Integer;
        FileName: Text[250];
        FileExt: Text[30];
        IdDrive: Text;
    begin
        CountCreated := 0;
        CountSkipped := 0;
        if not RecRef.Get(IncomingDocument."Related Record ID") then
            exit(false);
        if not GetTableIdNoDocTypeFromRecRef(RecRef, TableId, No, DocType) then
            exit(false);

        IncomingDocAttachment.SetRange("Incoming Document Entry No.", IncomingDocument."Entry No.");
        if not IncomingDocAttachment.FindSet() then
            exit(true);

        repeat
            IncomingDocAttachment.CalcFields(Content);
            if IncomingDocAttachment.Content.HasValue then begin
                FileExt := CopyStr(IncomingDocAttachment."File Extension", 1, MaxStrLen(FileExt));
                FileName := GetFileNameWithoutExtension(IncomingDocAttachment.Name, FileExt);
                if FileName = '' then
                    FileName := CopyStr(StrSubstNo('Attachment_%1', IncomingDocAttachment."Line No."), 1, MaxStrLen(FileName));

                DocumentAttachment.Reset();
                DocumentAttachment.SetRange("Table ID", TableId);
                DocumentAttachment.SetRange("No.", No);
                DocumentAttachment.SetRange("Document Type", DocType);
                DocumentAttachment.SetRange("File Name", FileName);
                if DocumentAttachment.FindFirst() then
                    CountSkipped += 1
                else begin
                    LineNo := GetNextLineNoForDocument(TableId, No, DocType);
                    DocumentAttachment.Init();
                    DocumentAttachment."Table ID" := TableId;
                    DocumentAttachment."No." := No;
                    DocumentAttachment."Document Type" := "Attachment Document Type".FromInteger(DocType);
                    DocumentAttachment."Line No." := LineNo;
                    DocumentAttachment."File Name" := FileName;
                    DocumentAttachment."File Extension" := FileExt;
                    IncomingDocAttachment.Content.CreateInStream(DocInStream);
                    TempBlob.CreateOutStream(DocOutStream);
                    CopyStream(DocOutStream, DocInStream);
                    TempBlob.CreateInStream(DocInStream);
                    if not DocumentAttachment.WritePermission() then
                        Error(MisisinDocActchPermision);
                    DocumentAttachment.Insert;
                    if UploadExistingAttachmentToCloud(DocumentAttachment, DocInStream, IdDrive) then begin
                        CountCreated += 1;
                        //Borrar Contenido del Incoming Document Attachment
                        Clear(IncomingDocAttachment.Content);
                        If DocumentAttachment.Get(DocumentAttachment."Table ID", DocumentAttachment."No.", DocumentAttachment."Document Type", DocumentAttachment."Line No.", DocumentAttachment.Id) then
                            IncomingDocument.URL := IdDrive;
                        IncomingDocAttachment.Modify();
                        IncomingDocument.Modify();
                    end;
                end;
            end;
        until IncomingDocAttachment.Next() = 0;
        exit(true);
    end;

    local procedure GetTableIdNoDocTypeFromRecRef(RecRef: RecordRef; var TableId: Integer; var No: Code[20]; var DocType: Integer): Boolean
    var
        F: FieldRef;
    begin
        TableId := RecRef.Number;
        DocType := 0;
        case TableId of
            Database::"Sales Header",
            Database::"Purchase Header":
                begin
                    F := RecRef.Field(1);  // Document Type
                    DocType := F.Value;
                    F := RecRef.Field(3);  // No.
                    No := F.Value;
                end;
            Database::"Sales Invoice Header",
            Database::"Sales Cr.Memo Header",
            Database::"Purch. Inv. Header",
            Database::"Purch. Cr. Memo Hdr.",
            Database::"Purch. Rcpt. Header",
            Database::"Sales Shipment Header":
                begin
                    F := RecRef.Field(3);  // No.
                    No := F.Value;
                end;
            Database::Customer,
            Database::Vendor,
            Database::Contact,
            Database::Item,
            Database::Job,
            Database::"G/L Account",
            Database::"Fixed Asset",
            Database::Employee,
            Database::"Bank Account",
            Database::Opportunity:
                begin
                    F := RecRef.Field(1);  // No.
                    No := F.Value;
                end;
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure GetNextLineNoForDocument(TableId: Integer; No: Code[20]; DocType: Integer): Integer
    var
        DocumentAttachment: Record "Document Attachment";
    begin
        DocumentAttachment.SetRange("Table ID", TableId);
        DocumentAttachment.SetRange("No.", No);
        DocumentAttachment.SetRange("Document Type", DocType);
        if DocumentAttachment.FindLast() then
            exit(DocumentAttachment."Line No." + 10000);
        exit(10000);
    end;

    local procedure GetFileNameWithoutExtension(Name: Text; FileExtension: Text) Result: Text[250]
    var
        LenExt: Integer;
        LenName: Integer;
    begin
        Result := CopyStr(Name, 1, MaxStrLen(Result));
        if Result = '' then exit;
        LenName := StrLen(Result);
        if FileExtension = '' then exit;
        if FileExtension[1] <> '.' then
            FileExtension := '.' + FileExtension;
        LenExt := StrLen(FileExtension);
        if LenName > LenExt then
            if LowerCase(CopyStr(Result, LenName - LenExt + 1, LenExt)) = LowerCase(FileExtension) then
                Result := CopyStr(CopyStr(Result, 1, LenName - LenExt), 1, MaxStrLen(Result));
    end;

    [EventSubscriber(ObjectType::Codeunit, 80, OnRunOnBeforeFinalizePosting, '', false, false)]
    local procedure OnRunOnBeforeFinalizePosting(var SalesHeader: Record "Sales Header"; var SalesShipmentHeader: Record "Sales Shipment Header"; var SalesInvoiceHeader: Record "Sales Invoice Header"; var SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var ReturnReceiptHeader: Record "Return Receipt Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; CommitIsSuppressed: Boolean; GenJnlLineExtDocNo: Code[35]; var EverythingInvoiced: Boolean; GenJnlLineDocNo: Code[20]; SrcCode: Code[10]; PreviewMode: Boolean)
    var
        DocumentAttachment: Record "Document Attachment";
        DocumentAttachment2: Record "Document Attachment";
        FolderMappingSH: Record "Google Drive Folder Mapping";
        FolderMappingSalesInv: Record "Google Drive Folder Mapping";
        FolderMappingSalesCrMemo: Record "Google Drive Folder Mapping";
        FolderMappingSalesShipment: Record "Google Drive Folder Mapping";
        RecRef: RecordRef;
    begin
        if PreviewMode then exit;
        CompanyInfo.Get();
        RecRef.GetTable(SalesHeader);
        If not FolderMappingSH.Get(Database::"Sales Header") then
            FolderMappingSH.init;
        if not FolderMappingSalesInv.Get(Database::"Sales Invoice Header") then
            FolderMappingSalesInv.init;
        if not FolderMappingSalesCrMemo.Get(Database::"Sales Cr.Memo Header") then
            FolderMappingSalesCrMemo.init;
        if not FolderMappingSalesShipment.Get(Database::"Sales Shipment Header") then
            FolderMappingSalesShipment.init;
        If (SalesInvoiceHeader."No." <> '') Or (SalesCrMemoHeader."No." <> '') then begin
            DocumentAttachment.SetRange("Table ID", Database::"Sales Header");
            DocumentAttachment.SetRange("No.", SalesHeader."No.");
            DocumentAttachment.SetRange("Document Type", SalesHeader."Document Type");
            DocumentAttachment.SetRange("Posted Document", false);
            if not DocumentAttachment.WritePermission() then Error(MisisinDocActchPermision);
            DocumentAttachment.ModifyAll("Posted Document", true);
        end;
        if (SalesInvoiceHeader."No." <> '') then begin
            DocumentAttachment.Reset();
            DocumentAttachment.SetRange("Table ID", Database::"Sales Invoice Header");
            DocumentAttachment.SetRange("No.", SalesInvoiceHeader."No.");
            if DocumentAttachment.FindFirst() then
                repeat
                // FolderMappingSH.MoveFileH(CompanyInfo."Data Storage Provider", DocumentAttachment, Database::"Sales Header", Database::"Sales Invoice Header", RecRef, SalesHeader."Document Date", SalesInvoiceHeader."Document Date", SalesHeader."No.", SalesInvoiceHeader."No.");
                //No mueve El documento
                until DocumentAttachment.Next() = 0;
        end;
        if (SalesCrMemoHeader."No." <> '') then begin
            DocumentAttachment.Reset();
            DocumentAttachment.SetRange("Table ID", Database::"Sales Cr.Memo Header");
            DocumentAttachment.SetRange("No.", SalesCrMemoHeader."No.");
            if DocumentAttachment.FindFirst() then
                repeat
                // FolderMappingSH.MoveFileH(CompanyInfo."Data Storage Provider", DocumentAttachment, Database::"Sales Header", Database::"Sales Cr.Memo Header", RecRef, SalesHeader."Document Date", SalesCrMemoHeader."Document Date", SalesHeader."No.", SalesCrMemoHeader."No.");
                //No mueve El documento
                until DocumentAttachment.Next() = 0;
        end;
        if (SalesShipmentHeader."No." <> '') then begin
            DocumentAttachment.Reset();
            DocumentAttachment.SetRange("Table ID", Database::"Sales Shipment Header");
            DocumentAttachment.SetRange("No.", SalesShipmentHeader."No.");
            if not DocumentAttachment.FindFirst() then begin
                DocumentAttachment.SetRange("Table ID", Database::"Sales Header");
                DocumentAttachment.SetRange("No.", SalesHeader."No.");
                DocumentAttachment.SetRange("Document Type", SalesHeader."Document Type");
                if DocumentAttachment.FindFirst() then
                    repeat
                        DocumentAttachment2 := DocumentAttachment;
                        DocumentAttachment2."Table ID" := Database::"Sales Shipment Header";
                        DocumentAttachment2."No." := SalesShipmentHeader."No.";
                        DocumentAttachment2."Document Type" := DocumentAttachment."Document Type"::Quote;
                        if not DocumentAttachment2.WritePermission() then Error(MisisinDocActchPermision);
                        DocumentAttachment2.Insert();

                    until DocumentAttachment.Next() = 0;
            end;
            if DocumentAttachment.FindFirst() then
                repeat
                // FolderMappingSH.MoveFileH(CompanyInfo."Data Storage Provider", DocumentAttachment, Database::"Sales Header", Database::"Sales Shipment Header", RecRef, SalesHeader."Document Date", SalesShipmentHeader."Document Date", SalesHeader."No.", SalesShipmentHeader."No.");
                //No mueve El documento
                until DocumentAttachment.Next() = 0;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, 80, OnBeforeDeleteAfterPosting, '', false, false)]
    local procedure OnBeforeDeleteAfterPosting(var SalesHeader: Record "Sales Header"; var SalesInvoiceHeader: Record "Sales Invoice Header"; var SalesCrMemoHeader: Record "Sales Cr.Memo Header"; var SkipDelete: Boolean; CommitIsSuppressed: Boolean; EverythingInvoiced: Boolean; var TempSalesLineGlobal: Record "Sales Line" temporary)
    var
        DocumentAttachment: Record "Document Attachment";
        FolderMappingSH: Record "Google Drive Folder Mapping";
        FolderMappingSalesInv: Record "Google Drive Folder Mapping";
        FolderMappingSalesCrMemo: Record "Google Drive Folder Mapping";
        RecRef: RecordRef;
    begin
        CompanyInfo.Get();
        RecRef.GetTable(SalesHeader);
        If not FolderMappingSH.Get(Database::"Sales Header") then
            exit;
        if not FolderMappingSalesInv.Get(Database::"Sales Invoice Header") then
            exit;
        if not FolderMappingSalesCrMemo.Get(Database::"Sales Cr.Memo Header") then
            exit;

        If (SalesInvoiceHeader."No." <> '') Or (SalesCrMemoHeader."No." <> '') then begin
            DocumentAttachment.SetRange("Table ID", Database::"Sales Header");
            DocumentAttachment.SetRange("No.", SalesHeader."No.");
            DocumentAttachment.SetRange("Document Type", SalesHeader."Document Type");
            DocumentAttachment.SetRange("Posted Document", false);
            if not DocumentAttachment.WritePermission() then Error(MisisinDocActchPermision);
            DocumentAttachment.ModifyAll("Posted Document", true);
        end;
        if (SalesInvoiceHeader."No." <> '') then begin
            DocumentAttachment.Reset();
            DocumentAttachment.SetRange("Table ID", Database::"Sales Invoice Header");
            DocumentAttachment.SetRange("No.", SalesInvoiceHeader."No.");
            if DocumentAttachment.FindFirst() then
                repeat
                // FolderMappingSH.MoveFileH(CompanyInfo."Data Storage Provider", DocumentAttachment, Database::"Sales Header", Database::"Sales Invoice Header", RecRef, SalesHeader."Document Date", SalesInvoiceHeader."Document Date", SalesHeader."No.", SalesInvoiceHeader."No.");
                //No mueve El documento
                until DocumentAttachment.Next() = 0;
        end;
        if (SalesCrMemoHeader."No." <> '') then begin
            DocumentAttachment.Reset();
            DocumentAttachment.SetRange("Table ID", Database::"Sales Cr.Memo Header");
            DocumentAttachment.SetRange("No.", SalesCrMemoHeader."No.");
            if DocumentAttachment.FindFirst() then
                repeat
                // FolderMappingSH.MoveFileH(CompanyInfo."Data Storage Provider", DocumentAttachment, Database::"Sales Header", Database::"Sales Cr.Memo Header", RecRef, SalesHeader."Document Date", SalesCrMemoHeader."Document Date", SalesHeader."No.", SalesCrMemoHeader."No.");
                //No mueve El documento
                until DocumentAttachment.Next() = 0;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, 90, OnRunOnBeforeFinalizePosting, '', false, false)]
    local procedure OnRunOnBeforeFinalizePosting2(var PurchaseHeader: Record "Purchase Header"; var PurchRcptHeader: Record "Purch. Rcpt. Header"; var PurchInvHeader: Record "Purch. Inv. Header"; var PurchCrMemoHdr: Record "Purch. Cr. Memo Hdr."; var ReturnShipmentHeader: Record "Return Shipment Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; CommitIsSuppressed: Boolean)
    var
        DocumentAttachment: Record "Document Attachment";
        DocumentAttachment2: Record "Document Attachment";
        FolderMappingSH: Record "Google Drive Folder Mapping";
        FolderMappingSalesInv: Record "Google Drive Folder Mapping";
        FolderMappingSalesCrMemo: Record "Google Drive Folder Mapping";
        FolderMappingSalesShipment: Record "Google Drive Folder Mapping";
        PostingPreviewNoTok: Label '***', Locked = true;
        RecRef: RecordRef;
    begin
        CompanyInfo.Get();
        RecRef.GetTable(PurchaseHeader);
        if (PurchaseHeader."Receiving No." = PostingPreviewNoTok) or (PurchaseHeader."Posting No." = PostingPreviewNoTok)
        or (PurchaseHeader."Return Shipment No." = PostingPreviewNoTok) then
            exit;
        If not FolderMappingSH.Get(Database::"Purchase Header") then
            FolderMappingSH.init;
        if not FolderMappingSalesInv.Get(Database::"Purch. Inv. Header") then
            FolderMappingSalesInv.init;
        if not FolderMappingSalesCrMemo.Get(Database::"Purch. Cr. Memo Hdr.") then
            FolderMappingSalesCrMemo.init;
        if not FolderMappingSalesShipment.Get(Database::"Purch. Rcpt. Header") then
            FolderMappingSalesShipment.init;
        If (PurchInvHeader."No." <> '') Or (PurchCrMemoHdr."No." <> '') then begin
            DocumentAttachment.SetRange("Table ID", Database::"Purchase Header");
            DocumentAttachment.SetRange("No.", PurchaseHeader."No.");
            DocumentAttachment.SetRange("Document Type", PurchaseHeader."Document Type");
            DocumentAttachment.SetRange("Posted Document", false);
            if not DocumentAttachment.WritePermission() then Error(MisisinDocActchPermision);
            DocumentAttachment.ModifyAll("Posted Document", true);
        end;
        if (PurchInvHeader."No." <> '') then begin
            DocumentAttachment.Reset();
            DocumentAttachment.SetRange("Table ID", Database::"Purch. Inv. Header");
            DocumentAttachment.SetRange("No.", PurchInvHeader."No.");
            if DocumentAttachment.FindFirst() then
                repeat
                // FolderMappingSH.MoveFileH(CompanyInfo."Data Storage Provider", DocumentAttachment, Database::"Purchase Header", Database::"Purch. Inv. Header", RecRef, PurchaseHeader."Document Date", PurchInvHeader."Document Date", PurchaseHeader."No.", PurchInvHeader."No.");
                //No mueve El documento
                until DocumentAttachment.Next() = 0;
        end;
        if (PurchCrMemoHdr."No." <> '') then begin
            DocumentAttachment.Reset();
            DocumentAttachment.SetRange("Table ID", Database::"Purch. Cr. Memo Hdr.");
            DocumentAttachment.SetRange("No.", PurchCrMemoHdr."No.");
            if DocumentAttachment.FindFirst() then
                repeat
                // FolderMappingSH.MoveFileH(CompanyInfo."Data Storage Provider", DocumentAttachment, Database::"Purchase Header", Database::"Purch. Cr. Memo Hdr.", RecRef, PurchaseHeader."Document Date", PurchCrMemoHdr."Document Date", PurchaseHeader."No.", PurchCrMemoHdr."No.");
                //No mueve El documento
                until DocumentAttachment.Next() = 0;
        end;
        if (PurchRcptHeader."No." <> '') then begin
            DocumentAttachment.Reset();
            DocumentAttachment.SetRange("Table ID", Database::"Purch. Rcpt. Header");
            DocumentAttachment.SetRange("No.", PurchRcptHeader."No.");
            if not DocumentAttachment.FindFirst() then begin
                DocumentAttachment.SetRange("Table ID", Database::"Purchase Header");
                DocumentAttachment.SetRange("No.", PurchaseHeader."No.");
                DocumentAttachment.SetRange("Document Type", PurchaseHeader."Document Type");
                if DocumentAttachment.FindFirst() then
                    repeat
                        DocumentAttachment2 := DocumentAttachment;
                        DocumentAttachment2."Table ID" := Database::"Purch. Rcpt. Header";
                        DocumentAttachment2."No." := PurchRcptHeader."No.";
                        DocumentAttachment2."Document Type" := DocumentAttachment."Document Type"::Quote;
                        if not DocumentAttachment2.WritePermission() then Error(MisisinDocActchPermision);
                        DocumentAttachment2.Insert();

                    until DocumentAttachment.Next() = 0;
            end;
            if DocumentAttachment.FindFirst() then
                repeat
                // FolderMappingSH.MoveFileH(CompanyInfo."Data Storage Provider", DocumentAttachment, Database::"Purchase Header", Database::"Purch. Rcpt. Header", RecRef, PurchaseHeader."Document Date", PurchRcptHeader."Document Date", PurchaseHeader."No.", PurchRcptHeader."No.");
                //No mueve El documento
                until DocumentAttachment.Next() = 0;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, 90, OnBeforeDeleteAfterPosting, '', false, false)]
    local procedure OnBeforeDeleteAfterPosting2(var PurchaseHeader: Record "Purchase Header"; var PurchInvHeader: Record "Purch. Inv. Header"; var PurchCrMemoHdr: Record "Purch. Cr. Memo Hdr."; var SkipDelete: Boolean; CommitIsSupressed: Boolean; var TempPurchLine: Record "Purchase Line" temporary; var TempPurchLineGlobal: Record "Purchase Line" temporary; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line")
    var
        DocumentAttachment: Record "Document Attachment";
        FolderMappingSH: Record "Google Drive Folder Mapping";
        FolderMappingSalesInv: Record "Google Drive Folder Mapping";
        FolderMappingSalesCrMemo: Record "Google Drive Folder Mapping";
        RecRef: RecordRef;
    begin
        CompanyInfo.Get();
        RecRef.GetTable(PurchaseHeader);
        If not FolderMappingSH.Get(Database::"Purchase Header") then
            exit;
        if not FolderMappingSalesInv.Get(Database::"Purch. Inv. Header") then
            exit;
        if not FolderMappingSalesCrMemo.Get(Database::"Purch. Cr. Memo Hdr.") then
            exit;

        If (PurchInvHeader."No." <> '') Or (PurchCrMemoHdr."No." <> '') then begin
            DocumentAttachment.SetRange("Table ID", Database::"Purchase Header");
            DocumentAttachment.SetRange("No.", PurchaseHeader."No.");
            DocumentAttachment.SetRange("Document Type", PurchaseHeader."Document Type");
            DocumentAttachment.SetRange("Posted Document", false);
            if not DocumentAttachment.WritePermission() then Error(MisisinDocActchPermision);
            DocumentAttachment.ModifyAll("Posted Document", true);
        end;
        if (PurchInvHeader."No." <> '') then begin
            DocumentAttachment.Reset();
            DocumentAttachment.SetRange("Table ID", Database::"Purch. Inv. Header");
            DocumentAttachment.SetRange("No.", PurchInvHeader."No.");
            if DocumentAttachment.FindFirst() then
                repeat
                // FolderMappingSH.MoveFileH(CompanyInfo."Data Storage Provider", DocumentAttachment, Database::"Purchase Header", Database::"Purch. Inv. Header", RecRef, PurchaseHeader."Document Date", PurchInvHeader."Document Date", PurchaseHeader."No.", PurchInvHeader."No.");
                //No mueve El documento
                until DocumentAttachment.Next() = 0;
        end;
        if (PurchCrMemoHdr."No." <> '') then begin
            DocumentAttachment.Reset();
            DocumentAttachment.SetRange("Table ID", Database::"Purch. Cr. Memo Hdr.");
            DocumentAttachment.SetRange("No.", PurchCrMemoHdr."No.");
            if DocumentAttachment.FindFirst() then
                repeat
                // FolderMappingSH.MoveFileH(CompanyInfo."Data Storage Provider", DocumentAttachment, Database::"Purchase Header", Database::"Purch. Cr. Memo Hdr.", RecRef, PurchaseHeader."Document Date", PurchCrMemoHdr."Document Date", PurchaseHeader."No.", PurchCrMemoHdr."No.");
                //No mueve El documento
                until DocumentAttachment.Next() = 0;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Document Attachment", OnAfterDeleteEvent, '', false, false)]
    local procedure OnAfterDeleteEvent(var Rec: Record "Document Attachment")
    var
        DeDonde: Text;
        DocumentAttachment: Record "Document Attachment";
    begin
        if Rec.IsTemporary then exit;
        CompanyInfo.Get();
        if CompanyInfo."Data Storage Provider" = CompanyInfo."Data Storage Provider"::Local then exit;
        Case CompanyInfo."Data Storage Provider" of
            CompanyInfo."Data Storage Provider"::"Google Drive":
                DeDonde := 'Google Drive';
            CompanyInfo."Data Storage Provider"::OneDrive:
                DeDonde := 'OneDrive';
            CompanyInfo."Data Storage Provider"::DropBox:
                DeDonde := 'DropBox';
            CompanyInfo."Data Storage Provider"::Strapi:
                DeDonde := 'Strapi';
        end;
        if Rec."Posted Document" then
            exit;
        //If Confirm('¿Desea eliminar el archivo de %1?', false, DeDonde) then
        //Si el Id Storage enta en otro documento sale sin borrar el archivo
        case CompanyInfo."Data Storage Provider" of
            CompanyInfo."Data Storage Provider"::"Google Drive":
                begin
                    DocumentAttachment.SetRange("Google Drive ID", Rec."Google Drive ID");
                    DocumentAttachment.SetFilter(Id, '<>%1', Rec.Id);
                    DocumentAttachment.SetFilter("Table ID", '<>%1', Rec."Table ID");
                    if DocumentAttachment.FindFirst() then
                        exit;
                    GoogleDriveManager.DeleteFile(Rec."Google Drive ID");
                end;

            CompanyInfo."Data Storage Provider"::OneDrive:
                begin
                    DocumentAttachment.SetRange("OneDrive ID", Rec."OneDrive ID");
                    DocumentAttachment.SetFilter(Id, '<>%1', Rec.Id);
                    DocumentAttachment.SetFilter("Table ID", '<>%1', Rec."Table ID");
                    if DocumentAttachment.FindFirst() then
                        exit;
                    OneDriveManager.DeleteFile(Rec."OneDrive ID");
                end;
            CompanyInfo."Data Storage Provider"::DropBox:
                begin
                    DocumentAttachment.SetRange("DropBox ID", Rec."DropBox ID");
                    DocumentAttachment.SetFilter(Id, '<>%1', Rec.Id);
                    DocumentAttachment.SetFilter("Table ID", '<>%1', Rec."Table ID");
                    if DocumentAttachment.FindFirst() then
                        exit;
                    DropBoxManager.DeleteFile(Rec."DropBox ID");
                end;
            CompanyInfo."Data Storage Provider"::Strapi:
                begin
                    DocumentAttachment.SetRange("Strapi ID", Rec."Strapi ID");
                    DocumentAttachment.SetFilter(Id, '<>%1', Rec.Id);
                    DocumentAttachment.SetFilter("Table ID", '<>%1', Rec."Table ID");
                    if DocumentAttachment.FindFirst() then
                        exit;
                    StrapiManager.DeleteFile(Rec."Strapi ID");
                end;
            CompanyInfo."Data Storage Provider"::SharePoint:
                begin
                    DocumentAttachment.SetRange("SharePoint ID", Rec."SharePoint ID");
                    DocumentAttachment.SetFilter(Id, '<>%1', Rec.Id);
                    DocumentAttachment.SetFilter("Table ID", '<>%1', Rec."Table ID");
                    if DocumentAttachment.FindFirst() then
                        exit;
                    SharePointManager.DeleteFile(Rec."SharePoint ID");
                end;
            CompanyInfo."Data Storage Provider"::Local:
                exit;
            else
                exit;
        end;
        //end;
    end;

    procedure UploadAttachment(var DocumentAttachment: Record "Document Attachment"; FileName: Text; FileExtension: Text): Boolean
    var
        TempBlob: Codeunit "Temp Blob";
        FileContent: Text;
        InStream: InStream;
        OutStream: OutStream;
        UploadResult: Boolean;
        FileMgt: Codeunit "File Management";
    begin
        // Only override if "Store in Google Drive" is true
        if not DocumentAttachment."Store in Google Drive" then
            exit(false); // We can't call the original method directly so return false to let standard flow continue

        if FileName <> '' then begin
            DocumentAttachment."File Name" := CopyStr(FileName, 1, MaxStrLen(DocumentAttachment."File Name"));
            DocumentAttachment."File Extension" := CopyStr(FileExtension, 1, MaxStrLen(DocumentAttachment."File Extension"));

            // For BC Cloud, we would need to use a different approach to get file content
            // This is a simplified example showing the concept
            TempBlob.CreateOutStream(OutStream);
            FileContent := 'Sample file content for demo purposes';
            OutStream.WriteText(FileContent);

            // Set file type based on extension
            SetDocumentAttachmentFileType(DocumentAttachment, FileExtension);

            // Upload to Google Drive
            exit(GoogleDriveManager.UploadFile(DocumentAttachment, TempBlob));
        end;

        exit(true);
    end;



    procedure DeleteAttachment(var DocumentAttachment: Record "Document Attachment"): Boolean
    begin
        // In a complete implementation, you might want to delete from Google Drive as well
        // But for simplicity, we're just deleting the record

        // Mark record as deleted
        DocumentAttachment.Delete();

        exit(true);
    end;

    procedure ImportAttachmentFromStream(var DocumentAttachment: Record "Document Attachment"; InStream: InStream; FileName: Text): Boolean
    var
        TempBlob: Codeunit "Temp Blob";
        FileExtension: Text;
        OutStream: OutStream;
        FileMgt: Codeunit "File Management";
    begin
        // Only override if "Store in Google Drive" is true
        if not DocumentAttachment."Store in Google Drive" then
            exit(false); // We can't call the original method directly

        FileExtension := FileMgt.GetExtension(FileName);
        if StrLen(FileExtension) > 30 then
            FileExtension := '';

        DocumentAttachment."File Name" := CopyStr(FileName, 1, MaxStrLen(DocumentAttachment."File Name"));
        DocumentAttachment."File Extension" := FileExtension;

        // Set file type based on extension
        SetDocumentAttachmentFileType(DocumentAttachment, FileExtension);

        // Copy InStream to TempBlob
        TempBlob.CreateOutStream(OutStream);
        CopyStream(OutStream, InStream);

        // Upload to Google Drive
        exit(GoogleDriveManager.UploadFile(DocumentAttachment, TempBlob));
    end;

    procedure SetDocumentAttachmentFileType(var DocumentAttachment: Record "Document Attachment"; FileExtension: Text)
    var
        FileType: Enum "Document Attachment File Type";
    begin
        if FileExtension = '' then begin
            if StrPos(DocumentAttachment."File Name", '.') > 0 then
                FileExtension := CopyStr(DocumentAttachment."File Name", StrLen(DocumentAttachment."File Name") - 3, 4);
            if StrPos(FileExtension, '.') > 0 then
                FileExtension := CopyStr(FileExtension, StrPos(FileExtension, '.') + 1, 3);
            FileExtension := '.' + FileExtension;
        end;
        case LowerCase(FileExtension) of
            '.pdf':
                FileType := FileType::PDF;
            '.jpg', '.jpeg', '.png', '.gif', '.bmp', '.tiff':
                FileType := FileType::Image;
            '.doc', '.docx', '.odt':
                FileType := FileType::Word;
            '.xls', '.xlsx', '.ods':
                FileType := FileType::Excel;
            '.xml':
                FileType := FileType::XML;
            else
                FileType := FileType::Other;
        end;
        DocumentAttachment."File Type" := FileType;
    end;

    internal procedure OnAfterGetRecord(var Maestro: Text; var Recargar: Boolean; RecRef: RecordRef; var Id: Text; No: Code[20]; Fecha: Date): Boolean
    var
        FolderMapping: Record "Google Drive Folder Mapping";
        Folder: Text;
        SubFolder: Text;
        Path: Text;

    begin
        CompanyInfo.Get();
        if not CompanyInfo."Funcionalidad extendida" then
            exit;
        case CompanyInfo."Data Storage Provider" of
            CompanyInfo."Data Storage Provider"::"Google Drive":
                begin
                    Maestro := No;
                    GoogleDriveManager.GetFolderMapping(RecRef.Number, Id);
                    SubFolder := FolderMapping.CreateSubfolderPath(RecRef.Number, No, Fecha, CompanyInfo."Data Storage Provider");
                    IF SubFolder <> '' then
                        Id := GoogleDriveManager.CreateFolderStructure(Id, SubFolder);
                    if CompanyInfo."Funcionalidad extendida" then
                        Recargar := true;
                end;
            CompanyInfo.
            "Data Storage Provider"::OneDrive:
                begin
                    Maestro := No;
                    Path := CompanyInfo."Root Folder" + '/';
                    FolderMapping.SetRange("Table ID", RecRef.Number);
                    if FolderMapping.FindFirst() Then begin
                        Id := FolderMapping."Default Folder Id";
                        Path += FolderMapping."Default Folder Name" + '/';
                    end;

                    SubFolder := FolderMapping.CreateSubfolderPath(RecRef.Number, No, Fecha, CompanyInfo."Data Storage Provider");
                    IF SubFolder <> '' then begin
                        Id := OneDriveManager.CreateFolderStructure(Id, SubFolder);
                        Path += SubFolder + '/'
                    end;
                    if CompanyInfo."Funcionalidad extendida" then
                        Recargar := true;
                end;
            CompanyInfo."Data Storage Provider"::DropBox:
                begin
                    Maestro := No;
                    FolderMapping.SetRange("Table ID", RecRef.Number);
                    if FolderMapping.FindFirst() Then Id := FolderMapping."Default Folder ID";
                    SubFolder := FolderMapping.CreateSubfolderPath(RecRef.Number, No, Fecha, CompanyInfo."Data Storage Provider");
                    IF SubFolder <> '' then
                        Id := DropBoxManager.CreateFolderStructure(Id, SubFolder);
                    if CompanyInfo."Funcionalidad extendida" then
                        Recargar := true;
                end;
            CompanyInfo."Data Storage Provider"::Strapi:
                begin
                    Maestro := No;
                    FolderMapping.SetRange("Table ID", RecRef.Number);
                    if FolderMapping.FindFirst() Then Id := FolderMapping."Default Folder ID";
                    SubFolder := FolderMapping.CreateSubfolderPath(RecRef.Number, No, Fecha, CompanyInfo."Data Storage Provider");
                    IF SubFolder <> '' then
                        Id := StrapiManager.CreateFolderStructure(Id, SubFolder);
                    if CompanyInfo."Funcionalidad extendida" then
                        Recargar := true;
                end;
            CompanyInfo."Data Storage Provider"::SharePoint:
                begin
                    Maestro := No;
                    FolderMapping.SetRange("Table ID", RecRef.Number);
                    if FolderMapping.FindFirst() Then Id := FolderMapping."Default Folder ID";
                    SubFolder := FolderMapping.CreateSubfolderPath(RecRef.Number, No, Fecha, CompanyInfo."Data Storage Provider");
                    IF SubFolder <> '' then
                        Id := SharePointManager.CreateFolderStructure(Id, SubFolder);
                    if CompanyInfo."Funcionalidad extendida" then
                        Recargar := true;
                end;
        end;
    end;

    internal procedure FuncionalidadExtendida(): Boolean
    begin
        if CompanyInfo.Get() then
            exit(CompanyInfo."Funcionalidad extendida");
        exit(false);
    end;

    internal procedure IsGoogleDrive(): Boolean
    begin
        if CompanyInfo.Get() then
            exit(CompanyInfo."Data Storage Provider" = CompanyInfo."Data Storage Provider"::"Google Drive");
        exit(false);
    end;

    internal procedure IsOneDrive(): Boolean
    begin
        if CompanyInfo.Get() then
            exit(CompanyInfo."Data Storage Provider" = CompanyInfo."Data Storage Provider"::OneDrive);
        exit(false);
    end;

    internal procedure IsDropBox(): Boolean
    begin
        if CompanyInfo.Get() then
            exit(CompanyInfo."Data Storage Provider" = CompanyInfo."Data Storage Provider"::DropBox);
        exit(false);
    end;

    internal procedure IsStrapi(): Boolean
    begin
        if CompanyInfo.Get() then
            exit(CompanyInfo."Data Storage Provider" = CompanyInfo."Data Storage Provider"::Strapi);
        exit(false);
    end;

    internal procedure IsSharePoint(): Boolean
    begin
        if CompanyInfo.Get() then
            exit(CompanyInfo."Data Storage Provider" = CompanyInfo."Data Storage Provider"::SharePoint);
        exit(false);
    end;

    internal procedure GetDataStorageProvider(): Enum "Data Storage Provider"
    begin
        if CompanyInfo.Get() then
            exit(CompanyInfo."Data Storage Provider");
        exit(CompanyInfo."Data Storage Provider"::Local);
    end;

    internal procedure GetRootFolderId(): Text
    begin
        if CompanyInfo.Get() then
            exit(CompanyInfo."Root Folder ID");
        exit('');
    end;

    internal procedure GetRootFolder(): Text
    begin
        if CompanyInfo.Get() then
            exit(CompanyInfo."Root Folder");
        exit('');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Document Attachment", 'OnBeforeHasContent', '', true, true)]
    local procedure OnBeforeHasContent(var DocumentAttachment: Record "Document Attachment"; var AttachmentIsAvailable: Boolean; var IsHandled: Boolean)
    begin
        if (DocumentAttachment."Store in Google Drive" or DocumentAttachment."Store in OneDrive" or DocumentAttachment."Store in DropBox" or DocumentAttachment."Store in Strapi") then begin
            AttachmentIsAvailable := true;
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Document Attachment", 'OnBeforeExport', '', true, true)]
    local procedure OnBeforeExport(var DocumentAttachment: Record "Document Attachment"; var IsHandled: Boolean; ShowFileDialog: Boolean)
    var
        CompanyInfo: Record "Company Information";
    begin
        CompanyInfo.Get();
        if CompanyInfo."Data Storage Provider" = CompanyInfo."Data Storage Provider"::Local then exit;
        if DocumentAttachment."Store in Google Drive" then begin
            IsHandled := true;
            GoogleDriveManager.OpenFileInBrowser(DocumentAttachment."Google Drive ID");
        end;
        if DocumentAttachment."Store in OneDrive" then begin
            IsHandled := true;
            OneDriveManager.OpenFileInBrowser(DocumentAttachment."OneDrive ID", false);
        end;
        if DocumentAttachment."Store in DropBox" then begin
            IsHandled := true;
            DropBoxManager.OpenFileInBrowser(DocumentAttachment."DropBox ID");
        end;
        if DocumentAttachment."Store in Strapi" then begin
            IsHandled := true;
            StrapiManager.OpenFileInBrowser(DocumentAttachment."Strapi ID");
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Document Attachment", 'OnBeforeGetAsTempBlob', '', true, true)]
    local procedure OnBeforeGetAsTempBlob(var DocumentAttachment: Record "Document Attachment"; var TempBlob: Codeunit "Temp Blob"; var IsHandled: Boolean)
    var
        GoogleDriveManager: Codeunit "Google Drive Manager";
        OneDriveManager: Codeunit "OneDrive Manager";
        DropBoxManager: Codeunit "DropBox Manager";
        StrapiManager: Codeunit "Strapi Manager";
        Base64Data: Text;
        OutStream: OutStream;
        Base64: Codeunit "Base64 Convert";
    begin
        if DocumentAttachment."Store in Google Drive" then begin
            If Not GoogleDriveManager.DownloadFileB64(DocumentAttachment."Google Drive ID", DocumentAttachment."File Name", false, Base64Data) then
                exit;
            TempBlob.CreateOutStream(OutStream);
            Base64.FromBase64(Base64Data, OutStream);
            IsHandled := true;
        end;
        if DocumentAttachment."Store in OneDrive" then begin
            If Not OneDriveManager.DownloadFileB64(DocumentAttachment."OneDrive ID", DocumentAttachment."File Name", false, Base64Data) then
                exit;
            TempBlob.CreateOutStream(OutStream);
            Base64.FromBase64(Base64Data, OutStream);
            IsHandled := true;
        end;
        if DocumentAttachment."Store in DropBox" then begin
            If Not DropBoxManager.DownloadFileB64('', DocumentAttachment."File Name", false, Base64Data) then
                exit;
            TempBlob.CreateOutStream(OutStream);
            Base64.FromBase64(Base64Data, OutStream);
            IsHandled := true;
        end;
        if DocumentAttachment."Store in Strapi" then begin
            Base64Data := StrapiManager.DownloadFileB64('', DocumentAttachment."Strapi ID", DocumentAttachment."File Name", false);
        end;
    end;

    [ServiceEnabled]
    procedure ping(base64Content: Text; tableId: text): Boolean
    begin
        exit(true);
    end;

    // Endpoint OData: publicar este codeunit como Web Service. POST .../ODataV4/DocAttachmentMgmtGDrive_UploadAttachment?company=...
    // Body JSON: { "base64Content": "...", "tableId": 36, "no": "ORD-001", "fileName": "doc.pdf", "documentType": 0 }
    [ServiceEnabled]
    procedure Uploadattachmentweb(base64Content: Text; tableId: Integer; no: Text; fileName: Text; documentType: Integer): Boolean
    var
        DocumentAttachment: Record "Document Attachment";
        RecRef: RecordRef;
        TempBlob: Codeunit "Temp Blob";
        OutStream: OutStream;
        Base64Convert: Codeunit "Base64 Convert";

    begin
        if fileName = '' then
            Error(ErrFileNameEmpty);

        if not GetRecordRefForUpload(tableId, no, documentType, RecRef) then
            Error(ErrRecordNotFound, tableId, no);

        TempBlob.CreateOutStream(OutStream);
        Base64Convert.FromBase64(base64Content, OutStream);

        Clear(DocumentAttachment);
        DocumentAttachment.SaveAttachment(RecRef, fileName, TempBlob);
        exit(true);
    end;

    procedure UploadFilesJson(filesJson: Text; AttachmentContext: Record "Document Attachment"): Boolean
    var
        Files: JsonArray;
        JsonToken: JsonToken;
        FileObject: JsonObject;
        FileName: Text;
        FileContent: Text;
        TempBlob: Codeunit "Temp Blob";
        OutStream: OutStream;
        DocumentAttachment: Record "Document Attachment";
        Base64Convert: Codeunit "Base64 Convert";
        RecRef: RecordRef;
        i: Integer;
    begin
        if AttachmentContext."Table ID" = 0 then
            Error(ErrUploadContextEmpty);
        if not GetRecordRefForAttachmentContext(AttachmentContext, RecRef) then
            Error(ErrRecordNotFound, AttachmentContext."Table ID", AttachmentContext."No.");
        if not Files.ReadFrom(filesJson) then
            Error(ErrUploadJsonInvalid);
        if Files.Count = 0 then
            exit(false);

        for i := 0 to Files.Count - 1 do begin
            Files.Get(i, JsonToken);
            FileObject := JsonToken.AsObject();
            if not FileObject.Get('name', JsonToken) then
                Error(ErrFileNameEmpty);
            FileName := JsonToken.AsValue().AsText();
            if FileName = '' then
                Error(ErrFileNameEmpty);
            if not FileObject.Get('content', JsonToken) then
                Error(ErrUploadJsonInvalid);
            FileContent := JsonToken.AsValue().AsText();

            Clear(TempBlob);
            TempBlob.CreateOutStream(OutStream);
            Base64Convert.FromBase64(FileContent, OutStream);
            Clear(DocumentAttachment);
            DocumentAttachment.SaveAttachment(RecRef, FileName, TempBlob);
        end;
        exit(true);
    end;

    procedure UploadFilesJsonForRecordId(filesJson: Text; SourceRecordId: RecordId): Boolean
    var
        Files: JsonArray;
        JsonToken: JsonToken;
        FileObject: JsonObject;
        FileName: Text;
        FileContent: Text;
        TempBlob: Codeunit "Temp Blob";
        OutStream: OutStream;
        DocumentAttachment: Record "Document Attachment";
        Base64Convert: Codeunit "Base64 Convert";
        RecRef: RecordRef;
        i: Integer;
    begin
        if SourceRecordId.TableNo = 0 then
            Error(ErrUploadContextEmpty);
        if not RecRef.Get(SourceRecordId) then
            Error(ErrRecordNotFound, SourceRecordId.TableNo, Format(SourceRecordId));
        if not Files.ReadFrom(filesJson) then
            Error(ErrUploadJsonInvalid);
        if Files.Count = 0 then
            exit(false);

        for i := 0 to Files.Count - 1 do begin
            Files.Get(i, JsonToken);
            FileObject := JsonToken.AsObject();
            if not FileObject.Get('name', JsonToken) then
                Error(ErrFileNameEmpty);
            FileName := JsonToken.AsValue().AsText();
            if FileName = '' then
                Error(ErrFileNameEmpty);
            if not FileObject.Get('content', JsonToken) then
                Error(ErrUploadJsonInvalid);
            FileContent := JsonToken.AsValue().AsText();

            Clear(TempBlob);
            TempBlob.CreateOutStream(OutStream);
            Base64Convert.FromBase64(FileContent, OutStream);
            Clear(DocumentAttachment);
            DocumentAttachment.SaveAttachment(RecRef, FileName, TempBlob);
        end;
        exit(true);
    end;

    local procedure GetRecordRefForAttachmentContext(AttachmentContext: Record "Document Attachment"; var RecRef: RecordRef): Boolean
    var
        Resource: Record Resource;
        SalesShipmentHeader: Record "Sales Shipment Header";
        PurchRcptHeader: Record "Purch. Rcpt. Header";
        VATReportHeader: Record "VAT Report Header";
        ServiceItem: Record "Service Item";
        ServiceHeader: Record "Service Header";
        ServiceLine: Record "Service Line";
        ServiceInvoiceHeader: Record "Service Invoice Header";
        ServiceCrMemoHeader: Record "Service Cr.Memo Header";
        ServiceContractHeader: Record "Service Contract Header";
    begin
        case AttachmentContext."Table ID" of
            Database::Customer,
            Database::Vendor,
            Database::Contact,
            Database::Item,
            Database::Job,
            Database::"G/L Account",
            Database::"Fixed Asset",
            Database::Employee,
            Database::"Bank Account",
            Database::Opportunity,
            Database::"Sales Header",
            Database::"Purchase Header",
            Database::"Sales Invoice Header",
            Database::"Sales Cr.Memo Header",
            Database::"Purch. Inv. Header",
            Database::"Purch. Cr. Memo Hdr.":
                exit(GetRecordRefForUpload(
                    AttachmentContext."Table ID",
                    AttachmentContext."No.",
                    AttachmentContext."Document Type".AsInteger(),
                    RecRef));
            Database::Resource:
                begin
                    if not Resource.Get(AttachmentContext."No.") then
                        exit(false);
                    RecRef.GetTable(Resource);
                    exit(true);
                end;
            Database::"Sales Shipment Header":
                begin
                    if not SalesShipmentHeader.Get(AttachmentContext."No.") then
                        exit(false);
                    RecRef.GetTable(SalesShipmentHeader);
                    exit(true);
                end;
            Database::"Purch. Rcpt. Header":
                begin
                    if not PurchRcptHeader.Get(AttachmentContext."No.") then
                        exit(false);
                    RecRef.GetTable(PurchRcptHeader);
                    exit(true);
                end;
            Database::"VAT Report Header":
                begin
                    if not VATReportHeader.Get(AttachmentContext."VAT Report Config. Code", AttachmentContext."No.") then
                        exit(false);
                    RecRef.GetTable(VATReportHeader);
                    exit(true);
                end;
            Database::"Service Item":
                begin
                    if not ServiceItem.Get(AttachmentContext."No.") then
                        exit(false);
                    RecRef.GetTable(ServiceItem);
                    exit(true);
                end;
            Database::"Service Header":
                begin
                    if not ServiceHeader.Get(AttachmentContext."Document Type", AttachmentContext."No.") then
                        exit(false);
                    RecRef.GetTable(ServiceHeader);
                    exit(true);
                end;
            Database::"Service Line":
                begin
                    if not ServiceLine.Get(AttachmentContext."Document Type", AttachmentContext."No.", AttachmentContext."Line No.") then
                        exit(false);
                    RecRef.GetTable(ServiceLine);
                    exit(true);
                end;
            Database::"Service Invoice Header":
                begin
                    if not ServiceInvoiceHeader.Get(AttachmentContext."No.") then
                        exit(false);
                    RecRef.GetTable(ServiceInvoiceHeader);
                    exit(true);
                end;
            Database::"Service Cr.Memo Header":
                begin
                    if not ServiceCrMemoHeader.Get(AttachmentContext."No.") then
                        exit(false);
                    RecRef.GetTable(ServiceCrMemoHeader);
                    exit(true);
                end;
            Database::"Service Contract Header":
                begin
                    case AttachmentContext."Document Type" of
                        AttachmentContext."Document Type"::"Service Contract":
                            ServiceContractHeader."Contract Type" := ServiceContractHeader."Contract Type"::Contract;
                        AttachmentContext."Document Type"::"Service Contract Quote":
                            ServiceContractHeader."Contract Type" := ServiceContractHeader."Contract Type"::Quote;
                    end;
                    if not ServiceContractHeader.Get(ServiceContractHeader."Contract Type", AttachmentContext."No.") then
                        exit(false);
                    RecRef.GetTable(ServiceContractHeader);
                    exit(true);
                end;
            else
                Error(ErrTableNotSupported, AttachmentContext."Table ID");
        end;
    end;

    local procedure GetRecordRefForUpload(tableId: Integer; no: Text; documentType: Integer; var RecRef: RecordRef): Boolean
    var
        SalesHeader: Record "Sales Header";
        PurchaseHeader: Record "Purchase Header";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        PurchaseInvoiceHeader: Record "Purch. Inv. Header";
        PurchaseCrMemoHeader: Record "Purch. Cr. Memo Hdr.";
        Customer: Record Customer;
        Vendor: Record Vendor;
        Contact: Record Contact;
        Item: Record Item;
        Job: Record Job;
        GLAccount: Record "G/L Account";
        FixedAsset: Record "Fixed Asset";
        Employee: Record Employee;
        BankAccount: Record "Bank Account";
        Opportunity: Record Opportunity;
    begin
        case tableId of
            Database::"Sales Header":
                begin
                    if not SalesHeader.Get(documentType, no) then exit(false);
                    RecRef.GetTable(SalesHeader);
                    exit(true);
                end;
            Database::"Purchase Header":
                begin
                    if not PurchaseHeader.Get(documentType, no) then exit(false);
                    RecRef.GetTable(PurchaseHeader);
                    exit(true);
                end;
            Database::"Sales Invoice Header":
                begin
                    if not SalesInvoiceHeader.Get(no) then exit(false);
                    RecRef.GetTable(SalesInvoiceHeader);
                    exit(true);
                end;
            Database::"Sales Cr.Memo Header":
                begin
                    if not SalesCrMemoHeader.Get(no) then exit(false);
                    RecRef.GetTable(SalesCrMemoHeader);
                    exit(true);
                end;
            Database::"Purch. Inv. Header":
                begin
                    if not PurchaseInvoiceHeader.Get(no) then exit(false);
                    RecRef.GetTable(PurchaseInvoiceHeader);
                    exit(true);
                end;
            Database::"Purch. Cr. Memo Hdr.":
                begin
                    if not PurchaseCrMemoHeader.Get(no) then exit(false);
                    RecRef.GetTable(PurchaseCrMemoHeader);
                    exit(true);
                end;
            Database::Customer:
                begin
                    if not Customer.Get(no) then exit(false);
                    RecRef.GetTable(Customer);
                    exit(true);
                end;
            Database::Vendor:
                begin
                    if not Vendor.Get(no) then exit(false);
                    RecRef.GetTable(Vendor);
                    exit(true);
                end;
            Database::Contact:
                begin
                    if not Contact.Get(no) then exit(false);
                    RecRef.GetTable(Contact);
                    exit(true);
                end;
            Database::Item:
                begin
                    if not Item.Get(no) then exit(false);
                    RecRef.GetTable(Item);
                    exit(true);
                end;
            Database::Job:
                begin
                    if not Job.Get(no) then exit(false);
                    RecRef.GetTable(Job);
                    exit(true);
                end;
            Database::"G/L Account":
                begin
                    if not GLAccount.Get(no) then exit(false);
                    RecRef.GetTable(GLAccount);
                    exit(true);
                end;
            Database::"Fixed Asset":
                begin
                    if not FixedAsset.Get(no) then exit(false);
                    RecRef.GetTable(FixedAsset);
                    exit(true);
                end;
            Database::Employee:
                begin
                    if not Employee.Get(no) then exit(false);
                    RecRef.GetTable(Employee);
                    exit(true);
                end;
            Database::"Bank Account":
                begin
                    if not BankAccount.Get(no) then exit(false);
                    RecRef.GetTable(BankAccount);
                    exit(true);
                end;
            Database::Opportunity:
                begin
                    if not Opportunity.Get(no) then exit(false);
                    RecRef.GetTable(Opportunity);
                    exit(true);
                end;
            else
                Error(ErrTableNotSupported, tableId);
        end;
    end;

    procedure UseSurfViewer(): Boolean
    begin
        if CompanyInfo.Get() then
            exit(CompanyInfo."Use Surf Doc Viewer");
        exit(false);
    end;

    procedure EmptySurfEmbedUrl(): Text
    var
        CompanyInf: Record "Company Information";
        BaseUrl: Text;
    begin
        if CompanyInf.Get() then
            BaseUrl := CompanyInf."Surf Doc Viewer URL";
        if BaseUrl = '' then
            BaseUrl := 'https://documentos.malla.es';
        exit(DelChr(BaseUrl, '>', '/') + '/embed?language=es-ES&factbox=1');
    end;

    procedure TryCreateEmbedUrl(FileName: Text; Extension: Text; ContentBase64: Text; var EmbedUrl: Text; var ErrorText: Text): Boolean
    begin
        exit(TryCreateSessionUrl(FileName, Extension, ContentBase64, false, EmbedUrl, ErrorText));
    end;

    procedure TryCreateExpandedUrl(FileName: Text; Extension: Text; ContentBase64: Text; var ExpandedUrl: Text; var ErrorText: Text): Boolean
    begin
        exit(TryCreateSessionUrl(FileName, Extension, ContentBase64, true, ExpandedUrl, ErrorText));
    end;

    procedure RunExpandedViewer(FileName: Text; Extension: Text; ContentBase64: Text)
    var
        Viewer: Page "GDrive Visor Ampliado";
        PdfViewer: Page "Pdf Viewer";
        ExpandedUrl: Text;
        ErrorText: Text;
    begin
        ContentBase64 := SanitizeContentBase64(ContentBase64);
        if ContentBase64 = '' then begin
            Message(CouldNotOpenExpandedLbl, EmptyContentErr);
            exit;
        end;
        // Sesión vía HttpClient del servidor BC; el iframe solo carga la URL.
        if TryCreateExpandedUrl(FileName, Extension, ContentBase64, ExpandedUrl, ErrorText) then begin
            Viewer.LoadPdfViaUrl(ExpandedUrl);
            Viewer.Run();
            exit;
        end;
        // Fallback: mismo PDFV del factbox clásico
        PdfViewer.LoadPdfFromBlob(ContentBase64);
        PdfViewer.Run();
    end;

    local procedure TryCreateSessionUrl(FileName: Text; Extension: Text; ContentBase64: Text; Expanded: Boolean; var ResultUrl: Text; var ErrorText: Text): Boolean
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JObj: JsonObject;
        JTok: JsonToken;
        Body: Text;
        ResponseText: Text;
        BaseUrl: Text;
        Mime: Text;
        SafeName: Text;
        RelUrl: Text;
        PreviewId: Text;
        Posted: Boolean;
        KeyName: Text;
    begin
        ResultUrl := '';
        ErrorText := '';
        ContentBase64 := SanitizeContentBase64(ContentBase64);
        if ContentBase64 = '' then begin
            ErrorText := EmptyContentErr;
            exit(false);
        end;

        if CompanyInfo.Get() then
            BaseUrl := CompanyInfo."Surf Doc Viewer URL";
        if BaseUrl = '' then
            BaseUrl := 'https://documentos.malla.es';
        BaseUrl := DelChr(BaseUrl, '>', '/');

        SafeName := FileName;
        if SafeName = '' then
            SafeName := 'document';
        if Extension = '' then
            Extension := ExtensionFromFileName(SafeName);
        Extension := LowerCase(DelChr(Extension, '<>', '. '));
        if (Extension <> '') and
           ((StrLen(SafeName) <= StrLen(Extension)) or
            (LowerCase(CopyStr(SafeName, StrLen(SafeName) - StrLen(Extension), StrLen(Extension) + 1)) <> '.' + Extension))
        then
            SafeName := SafeName + '.' + Extension;
        Mime := MimeFromExtension(Extension);

        JObj.Add('fileName', SafeName);
        JObj.Add('contentType', Mime);
        JObj.Add('contentBase64', ContentBase64);
        JObj.Add('deleteAfter', false);
        JObj.Add('language', 'es-ES');
        JObj.WriteTo(Body);

        Content.WriteFrom(Body);
        Content.GetHeaders(Headers);
        if Headers.Contains('Content-Type') then
            Headers.Remove('Content-Type');
        Headers.Add('Content-Type', 'application/json');
        Client.Timeout := 180000;
        Posted := Client.Post(BaseUrl + '/api/session', Content, Response);
        if not Posted then begin
            ErrorText := StrSubstNo(NoConnectionErr, BaseUrl);
            exit(false);
        end;
        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then begin
            ErrorText := StrSubstNo(HttpErr, Format(Response.HttpStatusCode), CopyStr(ResponseText, 1, 300));
            exit(false);
        end;
        if not JObj.ReadFrom(ResponseText) then begin
            ErrorText := StrSubstNo(NotJsonErr, CopyStr(ResponseText, 1, 300));
            exit(false);
        end;

        if Expanded then
            KeyName := 'expandedUrl'
        else
            KeyName := 'embedUrl';

        if JObj.Get(KeyName, JTok) then
            RelUrl := JTok.AsValue().AsText();

        if (RelUrl = '') and Expanded then begin
            if JObj.Get('previewId', JTok) then
                PreviewId := JTok.AsValue().AsText();
            if PreviewId <> '' then
                RelUrl := '/visorampliado/' + PreviewId;
        end;

        if RelUrl = '' then begin
            ErrorText := StrSubstNo(MissingKeyErr, KeyName, CopyStr(ResponseText, 1, 300));
            exit(false);
        end;
        if CopyStr(RelUrl, 1, 4) = 'http' then
            ResultUrl := RelUrl
        else
            ResultUrl := BaseUrl + RelUrl;
        exit(true);
    end;

    procedure SanitizeContentBase64(ContentBase64: Text): Text
    var
        CommaPos: Integer;
        CR: Char;
        LF: Char;
        Tab: Char;
    begin
        // En AL '\r\n\t' NO son escapes: borrarían las letras r/n/t del Base64.
        CR := 13;
        LF := 10;
        Tab := 9;
        ContentBase64 := DelChr(ContentBase64, '=', ' ');
        ContentBase64 := DelChr(ContentBase64, '=', Format(CR));
        ContentBase64 := DelChr(ContentBase64, '=', Format(LF));
        ContentBase64 := DelChr(ContentBase64, '=', Format(Tab));
        if StrPos(LowerCase(ContentBase64), 'base64,') > 0 then begin
            CommaPos := StrPos(ContentBase64, ',');
            if CommaPos > 0 then
                ContentBase64 := CopyStr(ContentBase64, CommaPos + 1);
        end;
        exit(ContentBase64);
    end;

    local procedure ExtensionFromFileName(FileName: Text): Text
    var
        i: Integer;
        Ext: Text;
    begin
        for i := StrLen(FileName) downto 1 do
            if FileName[i] = '.' then begin
                Ext := LowerCase(DelChr(CopyStr(FileName, i + 1), '=', ' '));
                if Ext <> '' then
                    exit(Ext);
                exit('pdf');
            end;
        exit('pdf');
    end;

    local procedure MimeFromExtension(Extension: Text): Text
    var
        Ext: Text;
    begin
        Ext := LowerCase(Extension);
        Ext := DelChr(Ext, '<', '.');
        case Ext of
            'pdf':
                exit('application/pdf');
            'jpg', 'jpeg':
                exit('image/jpeg');
            'png':
                exit('image/png');
            'gif':
                exit('image/gif');
            'bmp':
                exit('image/bmp');
            'tif', 'tiff':
                exit('image/tiff');
            'xml':
                exit('application/xml');
            'txt':
                exit('text/plain');
            'csv':
                exit('text/csv');
            'doc':
                exit('application/msword');
            'docx':
                exit('application/vnd.openxmlformats-officedocument.wordprocessingml.document');
            'xls':
                exit('application/vnd.ms-excel');
            'xlsx':
                exit('application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
            'ppt':
                exit('application/vnd.ms-powerpoint');
            'pptx':
                exit('application/vnd.openxmlformats-officedocument.presentationml.presentation');
            else
                exit('application/octet-stream');
        end;
    end;

}