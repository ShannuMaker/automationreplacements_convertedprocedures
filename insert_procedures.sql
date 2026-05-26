CREATE OR REPLACE PROCEDURE public.sp_insert_adminglobalsettingparamvalue(IN p_loginid character varying, IN p_orgid bigint, IN p_adminid character varying, IN p_gsp_id character varying, IN p_paramvalue json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	 DECLARE 
	 V_OrgID		BIGINT;
     V_AGS_UUID 	VARCHAR(50);
     V_GSP_Name		VARCHAR(50);
	 v_handler_invoked TEXT;
	 "ErrMsg" TEXT;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN 
				IF EXISTS(SELECT 'X' FROM GlobalSettingParam WHERE GSP_ID = P_GSP_ID LIMIT 1) THEN
				BEGIN
					IF NOT EXISTS(SELECT 'X' FROM AdminGlobalSettingParamValue 
									WHERE GSP_ID = P_GSP_ID AND CreatedBy = P_AdminID AND OrgID = P_OrgID LIMIT 1) THEN
					BEGIN
						SELECT GSP_Name INTO V_GSP_Name FROM GlobalSettingParam WHERE GSP_ID = P_GSP_ID;
						
						V_AGS_UUID := UPPER(REPLACE(UUID(), '-', ''));
				
						INSERT INTO AdminGlobalSettingParamValue(AGS_UUID, GSP_ID, GSP_Name, ParamValue, Created, CreatedBy, OrgID)
						VALUES
						(V_AGS_UUID, P_GSP_ID, V_GSP_Name, P_ParamValue, NOW(), P_AdminID, P_OrgID);
						
						SELECT s.sts, s.msg INTO sts, msg, V_AGS_UUID AS ags_uuid FROM StatusMessage as s WHERE sm_id = 1;
					END;
					ELSE IF EXISTS(SELECT 'X' FROM AdminGlobalSettingParamValue 
									WHERE GSP_ID = P_GSP_ID AND CreatedBy = P_AdminID AND OrgID = P_OrgID LIMIT 1) THEN
					BEGIN
--						SQL_SAFE_UPDATES := 0;					
						UPDATE AdminGlobalSettingParamValue
						SET 
						ParamValue	= P_ParamValue,
						Updated		= NOW(),
						UpdatedBy	= P_AdminID
						WHERE GSP_ID = P_GSP_ID AND CreatedBy = P_AdminID AND OrgID = P_OrgID;
						
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;
			
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 45;
					END;
					END IF;
					END IF;            
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 44;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 42;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_AdminGlobalSettingParamValue', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assetdetails(IN p_loginid character varying, IN p_orgid bigint, IN p_assetid character varying, IN p_assettype character varying, IN p_leasepartner character varying, IN p_makevalue character varying, IN p_vehiclecity character varying, IN p_boxstatus character varying, IN p_chassisnumber character varying, IN p_leaseagreementnum character varying, IN p_clientid character varying, IN p_vehiclenumber character varying, IN p_leasestartdate character varying, IN p_leaseenddate character varying, IN p_yearofmodel character varying, IN p_iotdevice character varying, IN p_comments character varying, IN p_statuscode character varying, IN p_statussubcode character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 				BIGINT;
    V_AD_ID					BIGINT;
    V_Flag					SMALLINT DEFAULT 0;
    V_AssetID 				VARCHAR(50);
    V_ASL_UUID 				VARCHAR(50);
    V_Asset_StatusCode		VARCHAR(50);
    V_StatusCode			VARCHAR(50);
    V_StatusSubCode			VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
    

    
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN	
			BEGIN  		
				IF EXISTS(SELECT 'X' FROM AssetDetails WHERE ChassisNumber = P_ChassisNumber 
									AND AssetID <> COALESCE(P_AssetID, '') AND OrgID = P_OrgID LIMIT 1) THEN
				BEGIN
					IF EXISTS(SELECT 'X' FROM AssetDetails WHERE ChassisNumber = P_ChassisNumber AND OrgID = P_OrgID  LIMIT 1) THEN
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 95;
                    END;
                    ELSE 
                    BEGIN
						SELECT sts, 'This Chasis number already addigned to another Asset'  AS msg FROM StatusMessage as s WHERE sm_ID = 95;
                    END;
                    END IF;
				END;
                ELSE IF EXISTS(SELECT 'X' FROM AssetDetails WHERE VehicleNumber = P_VehicleNumber
										AND AssetID <> COALESCE(P_AssetID, '') AND OrgID = P_OrgID LIMIT 1) THEN
				BEGIN
					IF EXISTS(SELECT 'X' FROM AssetDetails WHERE VehicleNumber = P_VehicleNumber AND OrgID = P_OrgID  LIMIT 1) THEN
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 96;
                    END;
                    ELSE 
                    BEGIN
						SELECT sts,  'This Vehicle number already addigned to another Asset' AS msg FROM StatusMessage as s WHERE sm_ID = 96;
                    END;
                    END IF;
				END;
				ELSE
                BEGIN
					V_AssetID := UPPER(REPLACE(UUID(), '-', ''));

					IF(COALESCE(P_AssetID, '') = '') THEN
					BEGIN
						IF (P_StatusSubCode = 'READY_TO_ASSIGN') THEN
                        BEGIN
--							START TRANSACTION;
							INSERT INTO AssetDetails(AssetID, AssetType, LeasePartner, MakeValue, VehicleCity, BoxStatus, 
							ChassisNumber, LeaseAgreementNum, ClientID, VehicleNumber, LeaseStartDate, LeaseEndDate, 
							YearofModel, IOTDevice, Comments, StatusCode, StatusSubCode, StatusAssignDate, RowStatus, Created, OrgID, CreatedBy)
							VALUES
							(V_AssetID, UPPER(REPLACE(P_AssetType, ' ', '_')), P_LeasePartner, P_MakeValue,	 P_VehicleCity, P_BoxStatus, 
							P_ChassisNumber, P_LeaseAgreementNum, P_ClientID, P_VehicleNumber, P_LeaseStartDate, P_LeaseEndDate, 
							P_YearofModel, P_IOTDevice, P_Comments, 'IDLE', 'READY_TO_ASSIGN', CURRENT_DATE, 'A', NOW(3), P_OrgID, P_LoginId);
							
							V_ASL_UUID := UPPER(REPLACE(UUID(), '-', ''));
							
							INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, StatusCode, StatusSubCode, StatusAssignDate, OrgID, Created, CreatedBy, RowStatus)
							VALUES
							(V_ASL_UUID, V_AssetID, 'VEHICLE', 'IDLE', 'READY_TO_ASSIGN', CURRENT_DATE, P_OrgID, NOW(3), P_LoginId, 'A');
							
							SELECT MAX(AD_ID) INTO V_AD_ID FROM AssetDetails LIMIT 1;
							SELECT s.sts, s.msg INTO sts, msg, V_AD_ID AS ast_autoincr, V_AssetID AS assetid FROM StatusMessage as s WHERE sm_id = 116;
--							COMMIT;
							
							
                        END;
                        ELSE 
                        BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 145;
						END;
                        END IF;
                    END;
					ELSE IF EXISTS (SELECT 'X' FROM AssetDetails WHERE OrgId = P_OrgId 
										AND AssetID = P_AssetID AND ReplaceAssetID IS NULL LIMIT 1) THEN
					BEGIN
						SELECT StatusCode INTO V_Asset_StatusCode FROM AssetDetails 
                        WHERE AssetID = P_AssetID AND OrgId = P_OrgId LIMIT 1;
                        
						SELECT ValueDescr INTO V_StatusCode 
						FROM LookupType WHERE TypeName = 'ASTCD' AND TypeValue IN (
                        SELECT ParentID FROM LookupType WHERE TypeName = 'ASTSB' AND ValueDescr = P_StatusSubCode);
            
						IF (P_StatusCode = V_Asset_StatusCode) THEN
						BEGIN
							IF (P_StatusSubCode IS NULL) OR (V_StatusCode = V_Asset_StatusCode) THEN
							BEGIN
								START TRANSACTION;
								SELECT JSON_ARRAYAGG(JSON_OBJECT("AssetID", AssetID, "AssetType", AssetType, "LeasePartner", LeasePartner, 
								"MakeValue", MakeValue, "VehicleCity", VehicleCity, "BoxStatus", BoxStatus,	"ChassisNumber", ChassisNumber, 
								"LeaseAgreementNum", LeaseAgreementNum, "ClientID", ClientID, "VehicleNumber", VehicleNumber, 
								"LeaseStartDate", LeaseStartDate, "LeaseEndDate", LeaseEndDate, "YearofModel", YearofModel, 
								"IOTDevice", IOTDevice, "Comments", Comments, "StatusCode", StatusCode, "StatusSubCode", StatusSubCode
								)) AS assets
								FROM AssetDetails
								WHERE AssetID = P_AssetID AND OrgId = P_OrgId; 
									
--								SQL_SAFE_UPDATES := 0;
								UPDATE AssetDetails
								SET 
								AssetType 			= UPPER(REPLACE(P_AssetType, ' ', '_')),
								LeasePartner 		= P_LeasePartner,		
								MakeValue 			= P_MakeValue,
								VehicleCity 		= P_VehicleCity,		
								BoxStatus 			= P_BoxStatus,		
								ChassisNumber 		= P_ChassisNumber,
								LeaseAgreementNum 	= P_LeaseAgreementNum,	
								ClientID 			= P_ClientID,		
								VehicleNumber 		= P_VehicleNumber,		
								LeaseStartDate 		= P_LeaseStartDate,
								LeaseEndDate		= P_LeaseEndDate,
								YearofModel 		= P_YearofModel,
								IOTDevice 			= P_IOTDevice, 
								Comments 			= P_Comments,
								StatusSubCode		= P_StatusSubCode,
								LastUpdated			= NOW(3),
								OrgID 				= P_OrgID,
								UpdatedBy			= P_LoginID
								WHERE AssetID = P_AssetID;
								
								IF NOT EXISTS(SELECT 'X' FROM AssetStatus_Logs WHERE AssetID = P_AssetID AND RowStatus = 'A' AND OrgID = P_OrgID LIMIT 1) THEN
								BEGIN
									V_ASL_UUID := UPPER(REPLACE(UUID(), '-', ''));
							
									INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, StatusCode, StatusSubCode, StatusAssignDate, OrgID, CreatedBy)
									VALUES
									(V_ASL_UUID, P_AssetID, 'VEHICLE', V_Asset_StatusCode, P_StatusSubCode, CURRENT_DATE, P_OrgID, P_LoginID);
								END;
								ELSE 
								BEGIN
									SELECT StatusCode, StatusSubCode INTO V_StatusCode, V_StatusSubCode
									FROM AssetStatus_Logs 
									WHERE AssetID = P_AssetID AND RowStatus = 'A' AND OrgID = P_OrgID ORDER BY Created DESC LIMIT 1;
								
									IF((COALESCE(V_StatusCode, '') <> V_Asset_StatusCode) OR (COALESCE(V_StatusSubCode, '') <> P_StatusSubCode)) THEN
									BEGIN
										V_ASL_UUID := UPPER(REPLACE(UUID(), '-', ''));
								
										INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, StatusCode, StatusSubCode, 
                                        StatusAssignDate, OrgID, CreatedBy)
										VALUES
										(V_ASL_UUID, P_AssetID, 'VEHICLE', V_Asset_StatusCode, P_StatusSubCode, 
                                        CASE WHEN (COALESCE(V_StatusCode, '') <> V_Asset_StatusCode) THEN CURRENT_DATE ELSE StatusAssignDate END, 
                                        P_OrgID, P_LoginID);
									END;
									END IF;
								END;
								END IF;
								
								
								SELECT AD_ID INTO V_AD_ID FROM AssetDetails WHERE AssetID = P_AssetID AND OrgID = P_OrgID ORDER BY Created DESC LIMIT 1;
							
								SELECT sts, CONCAT('Vehicle details ', LOWER(msg)) AS msg, V_AD_ID AS ast_autoincr, 
								CASE WHEN P_AssetID IS NULL THEN V_AssetID ELSE P_AssetID END AS assetid FROM StatusMessage as s WHERE sm_id = 2;
								COMMIT;
							END;
                            ELSE 
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 145;
							END;
							END IF;
                        END;
                        ELSE 
                        BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 81;
                        END;
                        END IF;
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 36;
					END;
					END IF;
					END IF;
				END;
				END IF;
				END IF;
            END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_AssetDetails', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    





END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assetdocuments(IN p_loginid character varying, IN p_orgid bigint, IN p_assetid character varying, IN p_vehicledocs json, IN p_assetdocs json, IN p_previousvalues json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
    
	DECLARE 
	V_OrgID 	BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM AssetDetails WHERE AssetID = P_AssetID AND OrgId = P_OrgId LIMIT 1) THEN
				BEGIN
					IF (P_PreviousValues IS NULL) THEN
                    BEGIN
						IF (COALESCE(P_VehicleDocs, '') <> '') THEN
						BEGIN
							DELETE FROM AssetDocuments WHERE AssetID = P_AssetID AND AssetFileType = 'VEHICLE_DOCUMENTS';
		
--							DROP TEMPORARY TABLE IF EXISTS TempAssetPhotoDocs;
--							CREATE TEMPORARY TABLE TempAssetPhotoDocs
--							SELECT UPPER(REPLACE(UUID(), '-','')) AS ASD_UUID, DocPath FROM LATERAL
--							(
-- SELECT (json_data->>')::VARCHAR(1000) AS DocPath
--							FROM (SELECT JSONB_PATH_QUERY(P_VehicleDocs::JSONB, "$[*]") json_data) t)jt;    

							DROP TABLE IF EXISTS TempAssetPhotoDocs;

							CREATE TEMP TABLE TempAssetPhotoDocs AS
							SELECT 
							    upper(replace(gen_random_uuid()::text,'-','')) AS ASD_UUID,
							    jsonb_array_elements_text(P_VehicleDocs::jsonb) AS DocPath;                        
							
							INSERT INTO AssetDocuments(ASD_UUID, AssetID, AssetDocType, AssetFileType, DocPath, CreatedBy, OrgID)
							SELECT ASD_UUID, P_AssetID, 'VEHICLE', 'VEHICLE_DOCUMENTS', DocPath, P_LoginId, P_OrgId FROM TempAssetPhotoDocs;
                        END;
                        END IF;
                        
                        IF (COALESCE(P_AssetDocs, '') <> '') THEN
						BEGIN
--							START TRANSACTION;
							DELETE FROM AssetDocuments WHERE AssetID = P_AssetID AND AssetFileType = 'SUPPORTING_DOCUMENTS';
		
--							DROP TEMPORARY TABLE IF EXISTS TempAssetDocs;
--							CREATE TEMPORARY TABLE TempAssetDocs
--							OPEN cur2 FOR SELECT UPPER(REPLACE(UUID(), '-','')) AS ASD_UUID, DocPath FROM LATERAL
--							(
-- SELECT (json_data->>')::VARCHAR(1000) AS DocPath
--							FROM (SELECT JSONB_PATH_QUERY(P_AssetDocs::JSONB, "$[*]") json_data) t)jt;      

							DROP TABLE IF EXISTS TempAssetDocs;

							CREATE TEMP TABLE TempAssetDocs AS
							SELECT 
							    upper(replace(gen_random_uuid()::text,'-','')) AS ASD_UUID,
							    jsonb_array_elements_text(P_AssetDocs::jsonb) AS DocPath;                          
							
							INSERT INTO AssetDocuments(ASD_UUID, AssetID, AssetDocType, AssetFileType, DocPath, CreatedBy, OrgID)
							SELECT ASD_UUID, P_AssetID, 'VEHICLE', 'SUPPORTING_DOCUMENTS', DocPath, P_LoginId, P_OrgId FROM TempAssetDocs;
								
							SELECT s.sts, s.msg INTO sts, msg, P_AssetID AS assetid FROM StatusMessage as s WHERE sm_Id = 1; 
--							COMMIT;
						END;
                        END IF;
					END;
					ELSE 
					BEGIN  

--						DROP TEMPORARY TABLE IF EXISTS TempAssetOldValues;
--						CREATE TEMPORARY TABLE TempAssetOldValues
--                        OPEN cur4 FOR SELECT AssetID, AssetType, LeasePartner, MakeValue, VehicleCity, BoxStatus, ChassisNumber, 
--						LeaseAgreementNum, ClientID, VehicleNumber, LeaseStartDate, LeaseEndDate
--                        FROM LATERAL
--						( SELECT
--												(json_data->>')::VARCHAR(100) AS AssetID,
--											(json_data->>')::VARCHAR(50) AS AssetType,
--										(json_data->>')::VARCHAR(100) AS LeasePartner,
--											(json_data->>')::VARCHAR(50) AS MakeValue,
--											(json_data->>')::VARCHAR(50) AS VehicleCity,
--											(json_data->>')::VARCHAR(100) AS BoxStatus,
--										(json_data->>')::VARCHAR(100) AS ChassisNumber,
--									(json_data->>')::VARCHAR(20) AS LeaseAgreementNum,
--											(json_data->>')::VARCHAR(50) AS ClientID,
--							 			(json_data->>')::VARCHAR(50) AS VehicleNumber,
--										(json_data->>')::VARCHAR(100) AS LeaseStartDate,
--										(json_data->>')::VARCHAR(100) AS LeaseEndDate 
--						FROM (SELECT JSONB_PATH_QUERY(P_PreviousValues::JSONB, "$[*]") json_data) t) AS JT1;


						DROP TABLE IF EXISTS TempAssetOldValues;

						CREATE TEMP TABLE TempAssetOldValues AS
						SELECT *
						FROM jsonb_to_recordset(P_PreviousValues::jsonb) AS JT1(
						    AssetID VARCHAR(100),
						    AssetType VARCHAR(50),
						    LeasePartner VARCHAR(100),
						    MakeValue VARCHAR(50),
						    VehicleCity VARCHAR(50),
						    BoxStatus VARCHAR(100),
						    ChassisNumber VARCHAR(100),
						    LeaseAgreementNum VARCHAR(20),
						    ClientID VARCHAR(50),
						    VehicleNumber VARCHAR(50),
						    LeaseStartDate VARCHAR(100),
						    LeaseEndDate VARCHAR(100)
						);
                        
						UPDATE AssetDetails A  
						SET 
						AssetID				= TA.AssetID,			
						AssetType				= TA.AssetType,			
						LeasePartner			= TA.LeasePartner,		
						MakeValue				= TA.MakeValue,	
						VehicleCity			= TA.VehicleCity,		
						BoxStatus				= TA.BoxStatus,		
						ChassisNumber			= TA.ChassisNumber,		
						LeaseAgreementNum		= TA.LeaseAgreementNum,	
						ClientID				= TA.ClientID,
						VehicleNumber 		= TA.VehicleNumber, 		
						LeaseStartDate		= TA.LeaseStartDate,		
						LeaseEndDate			= TA.LeaseEndDate
						FROM TempAssetOldValues TA WHERE A.AssetID = TA.AssetID
						AND A.AssetID = P_AssetID AND A.OrgId = P_OrgId; 
          
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 2;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 36;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_AssetDocuments', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assetmakedetails(IN p_loginid character varying, IN p_orgid bigint, IN p_assetmakename character varying, IN p_vehicletype character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE 
	V_OrgID 				BIGINT;
 	V_TypeValue 			INT;
 	V_ParentID	 			INT;
 	V_AssetMake_UUID		VARCHAR(50);
    V_OrgCode				VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	

	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN  
				IF EXISTS(SELECT 'X' FROM LookupType WHERE TypeName = 'ATYPE' AND ValueDescr = P_VehicleType LIMIT 1) THEN
				BEGIN	
					IF NOT EXISTS(SELECT 'X' FROM AssetMake WHERE (OrgID = 0 OR OrgID = P_OrgID)
										AND AssetMakeName = P_AssetMakeName AND VehicleType = P_VehicleType LIMIT 1) THEN
					BEGIN  
						V_AssetMake_UUID := UPPER(REPLACE(UUID(), '-', ''));
						
                        SELECT TypeValue INTO V_ParentID FROM LookupType
                        WHERE TypeName = 'ATYPE' AND ValueDescr = P_VehicleType;
                        
                        SELECT MAX(TypeValue) + 1 INTO V_TypeValue FROM AssetMake
                        WHERE VehicleType = P_VehicleType;
                        
						INSERT INTO AssetMake(AssetMake_UUID, AssetMakeName, TypeValue, VehicleType, ParentID, Created, CreatedBy, OrgID)
						VALUES
						(V_AssetMake_UUID, P_AssetMakeName, V_TypeValue, P_VehicleType, V_ParentID, NOW(3), P_LoginID, P_OrgID);
                        
						SELECT s.sts, s.msg INTO sts, msg, V_AssetMake_UUID AS assetmake_uuid FROM StatusMessage as s WHERE sm_ID = 143;
						END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 144;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 82;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_AssetMakeDetails', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_asset(IN p_loginid character varying, IN p_orgid bigint, IN p_vehicleid character varying, IN p_empid character varying, IN p_f_assigndate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 			BIGINT;
 	V_AssignLocation 	VARCHAR(50);
    V_VehicleID 		VARCHAR(50);
    V_EmpID				VARCHAR(50);
    V_F_EmpID			VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				IF EXISTS (SELECT 'X' FROM AssetDetails WHERE AssetID = P_VehicleID AND OrgID = P_OrgID LIMIT 1) THEN
				BEGIN
					IF EXISTS (SELECT 'X' FROM Employee WHERE EmpID = P_EmpID AND OrgID = P_OrgID LIMIT 1) 
								OR EXISTS (SELECT 'X' FROM Pre_VisaDetails WHERE ProcessID = P_EmpID AND OrgID = P_OrgID LIMIT 1) THEN
					BEGIN  
						SELECT Location INTO V_AssignLocation FROM AssetDetails WHERE AssetID = P_VehicleID;
						SELECT EmpID, F_EmpID INTO V_EmpID, V_F_EmpID FROM AssetDetails WHERE AssetID = P_VehicleID AND OrgID = P_OrgID LIMIT 1;

						IF (COALESCE(V_EmpID, '') <> P_EmpID) THEN
						BEGIN   
								
								IF NOT EXISTS(SELECT 'X' FROM AssetDetails WHERE EmpID = P_EmpID LIMIT 1) THEN
								BEGIN
--									START TRANSACTION;						
--									SQL_SAFE_UPDATES := 0;
									UPDATE EmployeeAsset_History
									SET
									AssetType		= 'VEHICLE',
									UnAssignDate	= NOW(3),
									Updated 		= NOW(3),
									UpdatedBy 		= P_LoginId,
									F_Status		= 2
									WHERE AssetID = P_VehicleID AND EmpID = V_EmpID;
																  
									IF NOT EXISTS(SELECT 'X' FROM EmployeeAsset_History WHERE EmpID = P_EmpID 
																AND AssetType = 'VEHICLE' AND F_Status = 1 AND OrgID = P_OrgID LIMIT 1) THEN
									BEGIN
										INSERT INTO EmployeeAsset_History(EmpAsset_UUID, AssetType, AssetID, EmpID, AssignDate, AssignLocation, Created, CreatedBy, OrgID, F_Status)
										VALUES(UPPER(REPLACE(UUID(), '-', '')), 'VEHICLE', P_VehicleID, P_EmpID, NOW(3), V_AssignLocation, NOW(3), P_LoginId, P_OrgId, 1);
									END;
									ELSE 
									BEGIN
										UPDATE EmployeeAsset_History
										SET
										AssetType 		= 'VEHICLE',
										AssignDate		= NOW(3),
										UnAssignDate	= NULL,
										Updated 		= NOW(3),
										UpdatedBy 		= P_LoginID,
										F_Status		= 1
										WHERE AssetID = P_VehicleID AND EmpID = P_EmpID;		
									END;
									END IF;
									
--									SQL_SAFE_UPDATES := 0;
									UPDATE AssetDetails
									SET
									EmpID			= P_EmpID,
									AssignDate 		= NOW(3),
									AssignLocation	= V_AssignLocation
									WHERE AssetID = P_VehicleID;
								
									SELECT s.sts, s.msg INTO sts, msg, P_EmpID AS empid FROM StatusMessage as s WHERE sm_ID = 90;
--									COMMIT;
								END;
                                ELSE 
                                BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 121;                                
                                END;
								END IF;
							
							
						END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 52;
						END;
                        END IF;
					
                    END;
                    ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 34;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 36;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Asset', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
				
   
							 
					          
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_asset_datetime(IN p_loginid character varying, IN p_orgid bigint, IN p_vehicleid character varying, IN p_empid character varying, IN p_assigndate character varying, IN p_assigntime character varying, IN p_assigncomments character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 				BIGINT;
 	V_EAH_ID 				BIGINT;
 	V_AD_ID					INT;
 	V_ASL_UUID 				VARCHAR(50);
    V_VehicleID 			VARCHAR(50);
    V_EmpID					VARCHAR(50);
    V_EmpAsset_UUID			VARCHAR(50);
    V_F_EmpID				VARCHAR(50);
 	V_AssignLocation 		VARCHAR(50);
    V_StatusCode			VARCHAR(50);
    V_StatusSubCode			VARCHAR(50);
    V_Emp_StatusCode		VARCHAR(50);
    V_Emp_StatusSubCode		VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN 
				IF EXISTS (SELECT 'X' FROM AssetDetails WHERE AssetID = P_VehicleID AND OrgID = P_OrgID LIMIT 1) THEN
				BEGIN
					IF EXISTS (SELECT 'X' FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A' AND EmpID = P_EmpID LIMIT 1) THEN		
					BEGIN  
						IF EXISTS (SELECT 'X' FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A' AND 
										EmpID = P_EmpID AND StatusCode NOT IN ('LEFT', 'ABSCONDED') LIMIT 1) THEN		
						BEGIN  
							SELECT AD_ID, Location, EmpID, F_EmpID INTO V_AD_ID, V_AssignLocation, V_EmpID, V_F_EmpID 
							FROM AssetDetails WHERE AssetID = P_VehicleID AND OrgID = P_OrgID LIMIT 1;
							
							SELECT StatusCode, StatusSubCode INTO V_Emp_StatusCode, V_Emp_StatusSubCode 
							FROM Employee WHERE EmpID = P_EmpID AND OrgID = P_OrgID LIMIT 1;
								
							SELECT StatusCode, StatusSubCode INTO V_StatusCode, V_StatusSubCode
							FROM AssetDetails
							WHERE AssetID = P_VehicleID AND RowStatus = 'A' AND OrgID = P_OrgID ORDER BY Created DESC LIMIT 1;
							
							IF (COALESCE(V_EmpID, '') <> P_EmpID) THEN
							BEGIN
								IF NOT EXISTS(SELECT 'X' FROM AssetDetails WHERE EmpID = P_EmpID AND OrgID = P_OrgID LIMIT 1) THEN
								BEGIN
--									START TRANSACTION;
--									SQL_SAFE_UPDATES := 0;
									UPDATE EmployeeAsset_History
									SET
									AssetType		= 'VEHICLE',
									UnAssignDate	= CURRENT_DATE,
									UnAssignTime	= DATE_FORMAT(NOW(), '%H:%i'),
									Updated 		= NOW(3),
									UpdatedBy 		= P_LoginId,
									F_Status		= 2
									WHERE AssetID = P_VehicleID AND EmpID = V_EmpID;
									
									V_EmpAsset_UUID := UPPER(REPLACE(UUID(), '-', ''));
									
									IF NOT EXISTS(SELECT 'X' FROM EmployeeAsset_History WHERE EmpID = P_EmpID AND AssetID = P_VehicleID
															AND AssetType = 'VEHICLE' AND UnAssignDate IS NULL AND OrgID = P_OrgID LIMIT 1) THEN	
									BEGIN
										INSERT INTO EmployeeAsset_History(EmpAsset_UUID, AssetType, AssetID, EmpID, AssignDate, AssignTime, 
										AssignComments, AssignLocation, Created, CreatedBy, OrgID, F_Status)
										VALUES(V_EmpAsset_UUID, 'VEHICLE', P_VehicleID, P_EmpID, P_AssignDate, P_AssignTime, 
										P_AssignComments, V_AssignLocation, NOW(3), P_LoginId, P_OrgId, 1);
									END;
									ELSE 
									BEGIN
										UPDATE EmployeeAsset_History
										SET
										AssetType 		= 'VEHICLE',
										AssignDate		= P_AssignDate,
										AssignTime		= P_AssignTime,
										AssignComments	= P_AssignComments,
										UnAssignDate	= NULL,
										UnAssignTime	= NULL,
										Updated 		= NOW(3),
										UpdatedBy 		= P_LoginID,
										F_Status		= 1
										WHERE AssetID = P_VehicleID AND EmpID = P_EmpID;
									END;
									END IF;
									
--									SQL_SAFE_UPDATES := 0;
									UPDATE AssetDetails
									SET
									EmpID				= P_EmpID,
									AssignDate 			= P_AssignDate,
									AssignTime			= P_AssignTime,
									AssignComments		= P_AssignComments,
									AssignLocation		= V_AssignLocation,
									StatusCode			= CASE WHEN V_Emp_StatusCode = 'LIVE' THEN 'UTILIZED' ELSE 'NON_UTILIZED' END,
									StatusSubCode		= NULL,
									StatusAssignDate	= CASE WHEN V_StatusCode = 'UTILIZED' AND V_Emp_StatusCode = 'LIVE' THEN StatusAssignDate 
														ELSE CURRENT_DATE END,
									LastUpdated			= NOW(3),
									UpdatedBy			= P_LoginID
									WHERE AssetID = P_VehicleID;
									
									V_ASL_UUID := UPPER(REPLACE(UUID(), '-', ''));
									
									INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, StatusCode, StatusSubCode, 
									StatusAssignDate, OrgID, CreatedBy)
									SELECT V_ASL_UUID, P_VehicleID, 'VEHICLE', 
									A.StatusCode, A.StatusSubCode, A.StatusAssignDate, P_OrgID, P_LoginID
									FROM AssetDetails A
									INNER JOIN AssetStatus_Logs AL ON AL.AssetID = A.AssetID
									WHERE A.AssetID = P_VehicleID AND ((A.StatusCode <> AL.StatusCode) OR (A.StatusSubCode <> AL.StatusSubCode))
									ORDER BY ASL_ID DESC LIMIT 1; 
									
									SELECT s.sts, s.msg INTO sts, msg, V_AD_ID AS ad_id, V_EmpAsset_UUID AS emp_asset_id FROM StatusMessage as s WHERE sm_ID = 90;
--									COMMIT;
								END;
								ELSE 
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 121;
								END;
								END IF;
							END;
							
							ELSE 
							BEGIN
								SELECT EAH_ID, EmpAsset_UUID INTO V_EAH_ID, V_EmpAsset_UUID
								FROM EmployeeAsset_History 
								WHERE AssetID = P_VehicleID 						
								ORDER BY Created DESC LIMIT 1; 
								
                                SELECT V_EAH_ID;
                                
--								SQL_SAFE_UPDATES := 0;
								UPDATE AssetDetails
								SET
								AssignDate 		= P_AssignDate,
								AssignTime		= P_AssignTime,
								AssignComments	= P_AssignComments,
								AssignLocation	= V_AssignLocation,
								LastUpdated		= NOW(3),
								UpdatedBy		= P_LoginID
								WHERE AssetID = P_VehicleID;
									
								UPDATE EmployeeAsset_History
								SET
								AssetType 		= 'VEHICLE',
								AssignDate		= P_AssignDate,
								AssignTime		= P_AssignTime,
								AssignComments	= P_AssignComments,
								UnAssignDate	= NULL,
								UnAssignTime	= NULL,
								Updated 		= NOW(3),
								UpdatedBy 		= P_LoginID,
								F_Status		= 1
								WHERE EAH_ID = V_EAH_ID;			
								
								SELECT sts, CONCAT('Asset ', LOWER(msg)) msg, V_AD_ID AS ad_id, 
								V_EmpAsset_UUID AS emp_asset_id FROM StatusMessage as s WHERE sm_ID = 2;
							END;
							END IF;
						
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 164;
						END;
						END IF;
                    END;
                    ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 34;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 36;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Asset_DateTime', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;



                        
				
   
							 
					          
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_asset_sim(IN p_loginid character varying, IN p_orgid bigint, IN p_simid character varying, IN p_empid character varying, IN p_f_assigndate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 				BIGINT;
 	V_AssignLocation 		VARCHAR(50);
    V_SimID 				VARCHAR(50);
    V_EmpID					VARCHAR(50);
    V_EmpAsset_UUID			VARCHAR(50);
    V_F_EmpID				VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" TEXT;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				IF EXISTS (SELECT 'X' FROM SimDetails WHERE SimID = P_SimID AND OrgID = P_OrgID LIMIT 1) THEN
				BEGIN
					IF EXISTS (SELECT 'X' FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A' AND 
									EmpID = P_EmpID AND StatusCode NOT IN ('LEFT', 'ABSCONDED') LIMIT 1) THEN		
					BEGIN  
						SELECT EmpID, F_EmpID INTO V_EmpID, V_F_EmpID FROM SimDetails WHERE SimID = P_SimID AND OrgID = P_OrgID LIMIT 1;

						IF (COALESCE(V_EmpID, '') <> P_EmpID) THEN
						BEGIN
                            IF NOT EXISTS(SELECT 'X' FROM SimDetails WHERE EmpID = P_EmpID AND OrgID = P_OrgID LIMIT 1) THEN
							BEGIN
--								START TRANSACTION;		
								V_EmpAsset_UUID := UPPER(REPLACE(UUID(), '-', ''));
								
--								SQL_SAFE_UPDATES := 0;
								UPDATE EmployeeAsset_History
								SET
								AssetType		= 'SIM',
								UnAssignDate	= NOW(3),
								Updated 		= NOW(3),
								UpdatedBy 		= P_LoginId,
								F_Status		= 2
								WHERE AssetID = P_SimID AND EmpID = V_EmpID;
															
								IF NOT EXISTS(SELECT 'X' FROM EmployeeAsset_History WHERE EmpID = P_EmpID 
														AND AssetType = 'SIM' AND F_Status = 1 AND OrgID = P_OrgID AND UnAssignDate IS NULL LIMIT 1) THEN
								BEGIN
									INSERT INTO EmployeeAsset_History(EmpAsset_UUID, AssetType, AssetID, EmpID, AssignDate, Created, CreatedBy, OrgID, F_Status)
									VALUES(V_EmpAsset_UUID, 'SIM', P_SimID, P_EmpID, NOW(3), NOW(3), P_LoginId, P_OrgId, 1);
								END;
								ELSE 
								BEGIN
									UPDATE EmployeeAsset_History
									SET
									AssetType 		= 'SIM',
									AssignDate		= NOW(3),
									UnAssignDate	= NULL,
									Updated 		= NOW(3),
									UpdatedBy 		= P_LoginID,
									F_Status		= 1
									WHERE AssetID = P_SimID AND EmpID = P_EmpID;		
								END;
								END IF;
								
--								SQL_SAFE_UPDATES := 0;
								UPDATE SimDetails
								SET
								EmpID			= P_EmpID,
								AssignDate 		= NOW(3),
								AssignLocation	= V_AssignLocation
								WHERE SimID = P_SimID;
							
								SELECT s.sts, s.msg INTO sts, msg, P_EmpID AS empid FROM StatusMessage as s WHERE sm_ID = 90;
								COMMIT;
								END;
							ELSE 
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 122;                                
							END;
							END IF;
                        END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 52;
						END;
                        END IF;
					
                    END;
                    ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 34;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 36;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Asset_Sim', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;



END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_client_excel(IN p_loginid character varying, IN p_orgid bigint, IN p_employeeclients json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE V_OrgID 				BIGINT;
    V_Count_1				INT;
    V_Count_2				INT;
 	V_ECD_ID 				BIGINT;
 	V_ESH_ID 				BIGINT;
 	V_EC_UUID 				VARCHAR(50);
 	V_ES_UUID 				VARCHAR(50);
 	V_Client_UUID 			VARCHAR(50);
 	V_ProjectLiveDate		VARCHAR(50);
 	V_EmpClientID 			VARCHAR(50);
 	V_UnAssignDate 			VARCHAR(50);
 	V_AssignDate 			VARCHAR(50);
    V_Flag					SMALLINT DEFAULT 0;
    V_StatusFlag			SMALLINT DEFAULT 0;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
--				DROP TEMPORARY TABLE IF EXISTS TempEmpProjectClientExcel;
--				CREATE TEMPORARY TABLE TempEmpProjectClientExcel
--				SELECT JT.Employee_ID, PrimaryClientName, SubClientName, ProcessHead_Name, 
--                FleetCoordinator_Name, Emp_ClientID, Project_Live_Date   
--                FROM LATERAL
--				( SELECT
--									(json_data->>')::VARCHAR(50) AS Employee_ID,
--							(json_data->>')::VARCHAR(50) AS PrimaryClientName,
--								(json_data->>')::VARCHAR(50) AS SubClientName,
--							(json_data->>')::VARCHAR(50) AS ProcessHead_Name,
--						(json_data->>')::VARCHAR(50) AS FleetCoordinator_Name,
--								(json_data->>')::VARCHAR(50) AS Emp_ClientID,
--							(json_data->>')::VARCHAR(50) AS Project_Live_Date
--FROM (SELECT JSONB_PATH_QUERY(P_EmployeeClients::JSONB, "$[*]") json_data) t) AS JT;	

				DROP TABLE IF EXISTS TempEmpProjectClientExcel;

				CREATE TEMP TABLE TempEmpProjectClientExcel AS
				SELECT *
				FROM jsonb_to_recordset(P_EmployeeClients::jsonb) AS JT(
				    Employee_ID VARCHAR(50),
				    PrimaryClientName VARCHAR(50),
				    SubClientName VARCHAR(50),
				    ProcessHead_Name VARCHAR(50),
				    FleetCoordinator_Name VARCHAR(50),
				    Emp_ClientID VARCHAR(50),
				    Project_Live_Date VARCHAR(50)
				);
            
				INSERT INTO ProcessHead(ProcessHead_UUID, ProcessHeadName, Client_UUID, OrgID, CreatedBy)
				SELECT UPPER(REPLACE(UUID(), '-', '')), ProcessHead_Name, Client_UUID, P_OrgID, P_LoginID
				FROM
				(
					SELECT DISTINCT SC.Client_UUID, T.ProcessHead_Name, PH.ProcessHead_UUID
					FROM TempEmpProjectClientExcel T
					LEFT JOIN PrimaryClientDetail PC ON PC.ClientName = T.PrimaryClientName
					LEFT JOIN ClientDetail SC ON SC.ClientName = T.SubClientName AND SC.PrimaryClient_UUID = PC.PrimaryClient_UUID
					LEFT JOIN ProcessHead PH ON PH.ProcessHeadName = T.ProcessHead_Name AND PH.Client_UUID = SC.Client_UUID
					WHERE PC.OrgID = P_OrgID AND ProcessHead_UUID IS NULL AND COALESCE(ProcessHead_Name, '') <> ''
				)A 
                WHERE A.ProcessHead_UUID IS NULL AND COALESCE(ProcessHead_Name, '') <> '';
                
				INSERT INTO FleetCoordinatorDetails(FC_UUID, FC_Name, ProcessHead_UUID, OrgID, CreatedBy)
				SELECT UPPER(REPLACE(UUID(), '-', '')), FleetCoordinator_Name, ProcessHead_UUID, P_OrgID, P_LoginID
				FROM
                (
					SELECT DISTINCT PH.ProcessHead_UUID, T.FleetCoordinator_Name, FC.FC_UUID
					FROM TempEmpProjectClientExcel T
					LEFT JOIN PrimaryClientDetail PC ON PC.ClientName = T.PrimaryClientName
					LEFT JOIN ClientDetail SC ON SC.ClientName = T.SubClientName AND SC.PrimaryClient_UUID = PC.PrimaryClient_UUID
                    LEFT JOIN ProcessHead PH ON PH.ProcessHeadName = T.ProcessHead_Name AND PH.Client_UUID = SC.Client_UUID
					LEFT JOIN FleetCoordinatorDetails FC ON FC.FC_Name = T.FleetCoordinator_Name AND FC.ProcessHead_UUID = PH.ProcessHead_UUID
					WHERE PC.OrgID = P_OrgID
				)A 
                WHERE A.FC_UUID IS NULL AND ProcessHead_UUID IS NOT NULL AND COALESCE(FleetCoordinator_Name, '') <> '';
                


				DROP TABLE IF EXISTS TempEmpClientsExcel;

				CREATE TEMP TABLE TempEmpClientsExcel AS
				SELECT *
				FROM
				(
				    SELECT DISTINCT 
				        T.Employee_ID,
				        T.PrimaryClientName,
				        T.SubClientName,
				        T.Emp_ClientID,
				        T.ProcessHead_Name,
				        T.FleetCoordinator_Name,
				        T.Project_Live_Date,
				        PC.PrimaryClient_UUID AS PrimaryClient_ID,
				        SC.Client_UUID AS SubClient_ID,
				        PH.ProcessHead_UUID,
				        FC.FC_UUID
				    FROM TempEmpProjectClientExcel T
				    LEFT JOIN PrimaryClientDetail PC 
				        ON PC.ClientName = T.PrimaryClientName
				    LEFT JOIN ClientDetail SC 
				        ON SC.ClientName = T.SubClientName 
				        AND SC.PrimaryClient_UUID = PC.PrimaryClient_UUID
				    LEFT JOIN ProcessHead PH 
				        ON PH.ProcessHeadName = T.ProcessHead_Name 
				        AND PH.Client_UUID = SC.Client_UUID
				    LEFT JOIN FleetCoordinatorDetails FC 
				        ON FC.FC_Name = T.FleetCoordinator_Name 
				        AND FC.ProcessHead_UUID = PH.ProcessHead_UUID
				    WHERE PC.OrgID = P_OrgID
				    AND T.Employee_ID IN (
				        SELECT EmpID 
				        FROM Employee 
				        WHERE OrgID = P_OrgID 
				        AND RowStatus = 'A'
				    )
				) TE
				
				LEFT JOIN LATERAL
				(
				    SELECT 
				        EmpID AS Emp_ID,
				        E.PrimaryClient_UUID,
				        E.Client_UUID,
				        E.EmpClientID,
				        E.ProcessHeadID,
				        E.FleetCoordinatorID,
				        ProjectLiveDate
				    FROM Employee E
				    WHERE E.OrgID = P_OrgID
				    AND E.EmpID = TE.Employee_ID
				    ORDER BY EmpID DESC
				    LIMIT 1
				) EM ON TRUE
				
				WHERE SubClient_ID IS NOT NULL
				AND (
				    (COALESCE(EM.PrimaryClient_UUID,'') = '' OR COALESCE(TE.PrimaryClient_ID,'') <> COALESCE(EM.PrimaryClient_UUID,''))
				
				    OR (COALESCE(EM.Client_UUID,'') = '' OR COALESCE(TE.SubClient_ID,'') <> COALESCE(EM.Client_UUID,''))
				
				    OR (COALESCE(EM.ProcessHeadID,'') = '' OR COALESCE(TE.ProcessHead_UUID,'') <> COALESCE(EM.ProcessHeadID,''))
				
				    OR (COALESCE(EM.FleetCoordinatorID,'') = '' OR COALESCE(TE.FC_UUID,'') <> COALESCE(EM.FleetCoordinatorID,''))
				
				    OR (COALESCE(EM.EmpClientID,'') = '' OR COALESCE(TE.Emp_ClientID,'') <> COALESCE(EM.EmpClientID,''))
				
				    OR (COALESCE(EM.ProjectLiveDate,'') = '' OR COALESCE(TE.Project_Live_Date,'') <> COALESCE(EM.ProjectLiveDate,''))
				);
--				DROP  TABLE IF EXISTS TempEmpClientsExcel;
--				CREATE TEMP TABLE TempEmpClientsExcel
--                 AS SELECT * FROM 
--				(
--					SELECT DISTINCT T.Employee_ID, T.PrimaryClientName, T.SubClientName, T.Emp_ClientID, 
--					T.ProcessHead_Name, T.FleetCoordinator_Name, T.Project_Live_Date, PC.PrimaryClient_UUID AS PrimaryClient_ID, 
--					SC.Client_UUID AS SubClient_ID, PH.ProcessHead_UUID, FC.FC_UUID
--					FROM TempEmpProjectClientExcel T
--					LEFT JOIN PrimaryClientDetail PC ON PC.ClientName = T.PrimaryClientName
--					LEFT JOIN ClientDetail SC ON SC.ClientName = T.SubClientName AND SC.PrimaryClient_UUID = PC.PrimaryClient_UUID
--					LEFT JOIN ProcessHead PH ON PH.ProcessHeadName = T.ProcessHead_Name AND PH.Client_UUID = SC.Client_UUID
--					LEFT JOIN FleetCoordinatorDetails FC ON FC.FC_Name = T.FleetCoordinator_Name AND FC.ProcessHead_UUID = PH.ProcessHead_UUID
--					WHERE PC.OrgID = P_OrgID
--					AND T.Employee_ID IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A')
--					
--				)TE
--				LEFT JOIN "LATERAL"
--				(
--					SELECT EmpID AS Emp_ID, E.PrimaryClient_UUID, E.Client_UUID, 
--					E.EmpClientID, E.ProcessHeadID, E.FleetCoordinatorID, ProjectLiveDate
--					FROM Employee E
--					WHERE E.OrgID = P_OrgID AND E.EmpID = TE.Employee_ID 
--					ORDER BY EmpID DESC
--				)EM
--				ON 1=1
--                WHERE SubClient_ID IS NOT NULL
--                AND ((COALESCE(EM.PrimaryClient_UUID, '') = '') OR (COALESCE(TE.PrimaryClient_ID, '') <> COALESCE(EM.PrimaryClient_UUID, ''))
--				OR ((COALESCE(EM.Client_UUID, '') = '') OR COALESCE(TE.SubClient_ID, '') <> COALESCE(EM.Client_UUID, ''))
--				OR ((COALESCE(EM.ProcessHeadID, '') = '') OR COALESCE(TE.ProcessHead_UUID, '') <> COALESCE(EM.ProcessHeadID, ''))
--				OR ((COALESCE(EM.FleetCoordinatorID, '') = '') OR COALESCE(TE.FC_UUID, '') <> COALESCE(EM.FleetCoordinatorID, ''))
--                OR ((COALESCE(EM.EmpClientID, '') = '') OR COALESCE(TE.Emp_ClientID, '') <> COALESCE(EM.EmpClientID, ''))
--				OR ((COALESCE(EM.ProjectLiveDate, '') = '') OR COALESCE(TE.Project_Live_Date, '') <> COALESCE(EM.ProjectLiveDate, '')));

--				START TRANSACTION;
--				SQL_SAFE_UPDATES := 0;
				UPDATE Employee E
				SET 
				FirstWorkingDate 		= CASE WHEN COALESCE(E.Client_UUID, '') = '' THEN CURRENT_DATE ELSE NULL END,
				PrimaryClient_UUID	= TC.PrimaryClient_ID,
				Client_UUID			= TC.SubClient_ID,
				EmpClientID 			= TC.Emp_ClientID,
				ProcessHeadID			= TC.ProcessHead_UUID, 
				FleetCoordinatorID	= TC.FC_UUID,
				ProjectLiveDate		= TC.Project_Live_Date,
				StatusCode			= CASE WHEN E.Client_UUID IS NULL THEN 'LIVE' ELSE E.StatusCode END,
				StatusSubCode			= CASE WHEN E.Client_UUID IS NULL THEN NULL ELSE E.StatusSubCode END,
				Updated				= NOW(3),
				E.UpdatedBy				= P_LoginID
				FROM TempEmpClientsExcel TC WHERE TC.Employee_ID = E.EmpID
				AND E.OrgID = P_OrgID AND (E.Client_UUID IS NULL OR (TC.SubClient_ID = E.Client_UUID));
                
				INSERT INTO EmployeeClientDetails(EC_UUID, EmpID, PrimaryClient_UUID, Client_UUID, 
				EmpClientID, AssignDate, OrgID, CreatedBy)
                SELECT UPPER(REPLACE(UUID(), '-', '')), Employee_ID, PrimaryClient_ID, SubClient_ID, 
                Emp_ClientID, Project_Live_Date, P_OrgID, P_LoginID
                FROM TempEmpClientsExcel TC 
                LEFT JOIN (SELECT ECD_ID, EmpID, PrimaryClient_UUID, Client_UUID, EmpClientID, AssignDate, UnAssignDate, OrgID, CreatedBy, 
				ROW_NUMBER() OVER(PARTITION BY EmpID ORDER BY ECD_ID DESC) AS rn
				FROM EmployeeClientDetails
				)EC ON TC.Employee_ID = EC.EmpID AND EC.rn = 1
                WHERE EC.EmpID IS NULL OR EC.UnAssignDate IS NOT NULL; 
                
            
				INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, 
				StartDate, EndDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
				SELECT UPPER(REPLACE(UUID(), '-', '')) AS NewUUID, E.EmpID AS Employee_ID, E.StatusCode, E.StatusSubCode, 
				CURRENT_DATE, NULL, NULL, NULL, P_OrgID, P_LoginID
				FROM TempEmpClientsExcel TC
				INNER JOIN Employee E ON E.EmpID = TC.Employee_ID
				LEFT JOIN (SELECT ES1.* FROM EmployeeStatus_Logs ES1 
                INNER JOIN (
							SELECT EmpID, MAX(ESH_ID) AS MaxESH_ID FROM EmployeeStatus_Logs GROUP BY EmpID
							) ES2 ON ES1.EmpID = ES2.EmpID AND ES1.ESH_ID = ES2.MaxESH_ID
				) ES ON ES.EmpID = E.EmpID
				WHERE COALESCE(E.StatusCode, '') <> COALESCE(ES.StatusCode, '') OR COALESCE(E.StatusSubCode, '') <> COALESCE(ES.StatusSubCode, '');
            
				UPDATE AssetDetails A
                SET
				StatusCode			= CASE WHEN E.StatusCode = 'LIVE' THEN 'UTILIZED' ELSE 'NON_UTILIZED' END,
				StatusSubCode			= NULL,
				StatusAssignDate		= CASE WHEN (E.StatusCode <> A.StatusCode) THEN CURRENT_DATE ELSE A.StatusAssignDate END,
				LastUpdated			= NOW(),
				A.UpdatedBy				= P_LoginID
				FROM Employee E WHERE E.EmpID = A.EmpID
                AND A.OrgID = P_OrgID AND A.EmpID IN (SELECT Employee_ID FROM TempEmpClientsExcel);
						
				INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, 
                StatusCode, StatusSubCode, StatusAssignDate, OrgID, CreatedBy)
				SELECT UPPER(REPLACE(UUID(), '-', '')), A.AssetID, 'VEHICLE', 
                A.StatusCode, A.StatusSubCode, A.StatusAssignDate, P_OrgID, P_LoginID
				FROM AssetDetails A
				INNER JOIN AssetStatus_Logs AL ON AL.AssetID = A.AssetID
				WHERE A.OrgID = P_OrgID AND A.EmpID IN (SELECT Employee_ID FROM TempEmpClientsExcel)
                AND ((AL.StatusCode <> A.StatusCode) OR (AL.StatusSubCode <> A.StatusSubCode))
                GROUP BY A.AssetID, A.StatusCode, A.StatusSubCode, A.StatusAssignDate
				ORDER BY MAX(ASL_ID) DESC; 
				
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
				COMMIT;
               
				DROP TABLE IF EXISTS TempEmpClientDetailsExcel;
				CREATE TEMP TABLE TempEmpClientDetailsExcel(employee_id VARCHAR(50), remarks VARCHAR(100));
				
				INSERT INTO TempEmpClientDetailsExcel(employee_id, remarks)
				SELECT COALESCE(Employee_ID, '') AS employee_id, 'Invalid EmployeeID' AS remarks
				FROM TempEmpProjectClientExcel 
				WHERE Employee_ID NOT IN (SELECT Employee_ID FROM TempEmpClientsExcel);
                
				
				INSERT INTO TempEmpClientDetailsExcel(employee_id, remarks)
				SELECT COALESCE(Employee_ID, '') AS employee_id, 'Primary Client already exists' AS remarks
				FROM TempEmpProjectClientExcel TE
                LEFT JOIN Employee E ON E.EmpID = TE.Employee_ID AND RowStatus = 'A'
                LEFT JOIN PrimaryClientDetail PC ON PC.PrimaryClient_UUID = E.PrimaryClient_UUID
				WHERE (E.PrimaryClient_UUID IS NOT NULL AND (COALESCE(TE.PrimaryClientName, '') <> COALESCE(PC.ClientName, '')));
				
				INSERT INTO TempEmpClientDetailsExcel(employee_id, remarks)
				SELECT COALESCE(Employee_ID, '') AS employee_id, 'Invalid Primary Client' AS remarks
				FROM TempEmpProjectClientExcel 
				WHERE PrimaryClientName NOT IN (SELECT ClientName FROM PrimaryClientDetail);
				
				INSERT INTO TempEmpClientDetailsExcel (employee_id, remarks)
                SELECT COALESCE(Employee_ID, '') AS employee_id, 'Sub Client already exists' AS remarks 
				FROM TempEmpProjectClientExcel TE
                LEFT JOIN Employee E ON E.EmpID = TE.Employee_ID AND RowStatus = 'A'
                LEFT JOIN ClientDetail SC ON SC.Client_UUID = E.Client_UUID
				WHERE (E.Client_UUID IS NOT NULL AND (COALESCE(TE.SubClientName, '') <> COALESCE(SC.ClientName, '')));
                
				INSERT INTO TempEmpClientDetailsExcel (employee_id, remarks)
                SELECT COALESCE(Employee_ID, '') AS employee_id, 'Invalid Sub Client' AS remarks 
				FROM
                (
					SELECT DISTINCT Employee_ID, SC.PrimaryClient_UUID, T.SubClientName, SC.Client_UUID
					FROM TempEmpProjectClientExcel T
					LEFT JOIN PrimaryClientDetail PC ON PC.ClientName = T.PrimaryClientName
					LEFT JOIN ClientDetail SC ON SC.ClientName = T.SubClientName AND SC.PrimaryClient_UUID = PC.PrimaryClient_UUID
					WHERE PC.OrgID = P_OrgID
				)A 
                WHERE A.Client_UUID IS NULL;

				INSERT INTO TempEmpClientDetailsExcel(employee_id, remarks)
				SELECT TP.Employee_ID AS employee_id, 'Employee ClientID Already Exists' AS remarks
				FROM TempEmpProjectClientExcel TP
                LEFT JOIN Employee E ON E.EmpID = TP.Employee_ID
				WHERE TP.Emp_ClientID <> E.EmpClientID;

				INSERT INTO TempEmpClientDetailsExcel (employee_id, remarks)
				SELECT COALESCE(Employee_ID, '') AS employee_id, 'Invalid ProcessHead' AS remarks 
				FROM
                (
					SELECT DISTINCT Employee_ID, SC.Client_UUID, T.ProcessHead_Name, PH.ProcessHead_UUID
					FROM TempEmpProjectClientExcel T
					LEFT JOIN PrimaryClientDetail PC ON PC.ClientName = T.PrimaryClientName
					LEFT JOIN ClientDetail SC ON SC.ClientName = T.SubClientName AND SC.PrimaryClient_UUID = PC.PrimaryClient_UUID
                    LEFT JOIN ProcessHead PH ON PH.ProcessHeadName = T.ProcessHead_Name AND PH.Client_UUID = SC.Client_UUID
					WHERE PC.OrgID = P_OrgID AND ProcessHead_Name IS NOT NULL
				)A 
                WHERE A.ProcessHead_UUID IS NULL;

				INSERT INTO TempEmpClientDetailsExcel (employee_id, remarks)
				SELECT COALESCE(Employee_ID, '') AS employee_id, 'Invalid FleetCoordinator' AS remarks 
				FROM
                (
					SELECT DISTINCT Employee_ID, PH.ProcessHead_UUID, T.FleetCoordinator_Name, FC.FC_UUID
					FROM TempEmpProjectClientExcel T
					LEFT JOIN PrimaryClientDetail PC ON PC.ClientName = T.PrimaryClientName
					LEFT JOIN ClientDetail SC ON SC.ClientName = T.SubClientName AND SC.PrimaryClient_UUID = PC.PrimaryClient_UUID
                    LEFT JOIN ProcessHead PH ON PH.ProcessHeadName = T.ProcessHead_Name AND PH.Client_UUID = SC.Client_UUID
					LEFT JOIN FleetCoordinatorDetails FC ON FC.FC_Name = T.FleetCoordinator_Name AND FC.ProcessHead_UUID = PH.ProcessHead_UUID
					WHERE PC.OrgID = P_OrgID AND FleetCoordinator_Name IS NOT NULL
				)A 
                WHERE A.FC_UUID IS NULL;

				OPEN cur2 FOR SELECT employee_id, MAX(remarks) AS remarks FROM TempEmpClientDetailsExcel 
				WHERE COALESCE(employee_id, '') <> ''
				GROUP BY employee_id;        
            END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END; 
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Client_Excel', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
                



END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_empclient_inventory(IN p_loginid character varying, IN p_orgid bigint, IN p_empid character varying, IN p_client_uuid character varying, IN p_clientinventory json, IN p_assigndate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE
	V_OrgID 			BIGINT;
 	V_EC_UUID 			VARCHAR(50);
 	V_Client_UUID 		VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN	
				IF EXISTS(SELECT 'X' FROM Employee WHERE EmpID = P_EmpID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
				BEGIN
					IF EXISTS(SELECT 'X' FROM ClientDetail WHERE Client_UUID = P_Client_UUID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
					BEGIN
						IF EXISTS(SELECT 'X' FROM Employee WHERE EmpID = P_EmpID AND Client_UUID = P_Client_UUID 
																AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN
--							DROP TEMPORARY TABLE IF EXISTS TempDocPaths;
--							CREATE TEMPORARY TABLE TempDocPaths
--							SELECT ClientInventorys FROM LATERAL(
-- SELECT (json_data->>')::VARCHAR(1000) AS ClientInventorysFROM (SELECT JSONB_PATH_QUERY(P_ClientInventory::JSONB, "$[*]") json_data) t) jt1;
--													
							DROP TABLE IF EXISTS TempDocPaths;

							CREATE TEMP TABLE TempDocPaths AS
							SELECT jsonb_array_elements_text(P_ClientInventory::jsonb) AS ClientInventorys;


							IF EXISTS(SELECT 'X' FROM ClientInventoryDetail WHERE OrgID = P_OrgID
											AND ClientInventory_UUID IN (SELECT ClientInventorys FROM TempDocPaths)) THEN
							BEGIN
								IF NOT EXISTS(SELECT 'X' FROM EmpClientInventory_History WHERE UnAssignDate IS NULL AND OrgID = P_OrgID 
											AND ClientInventory_UUID IN (SELECT ClientInventorys FROM TempDocPaths) AND EmpID = P_EmpID) THEN
								BEGIN
									INSERT INTO EmpClientInventory_History(EmpID, Client_UUID, ClientInventory_UUID, AssignDate, CreatedBy, OrgID)
									SELECT P_EmpID, P_Client_UUID, ClientInventorys, P_AssignDate, P_LoginID, P_OrgID FROM TempDocPaths
									WHERE ClientInventorys NOT IN (SELECT ClientInventory_UUID FROM EmpClientInventory_History 
																WHERE EmpID = P_EmpID AND OrgID = P_OrgID AND UnAssignDate IS NULL);
								
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 92;
								END;
								ELSE
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 86;
								END;
								END IF;
							END;
							ELSE
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 87;
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 88;
						END;
						END IF;
                    END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 82;
					END;
					END IF;
				END;
                ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 34;
                END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_EmpClient_Inventory', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
		
            
						
                    
            
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_employee_archive_byid(IN p_loginid character varying, IN p_orgid bigint, IN p_empid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 	BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	
    
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM Employee WHERE OrgID = P_OrgID AND EmpID = P_EmpID 
								AND RowStatus = 'A' AND StatusCode = 'LEFT' AND IsArchived = 0 LIMIT 1) THEN
				BEGIN 
					IF EXISTS(SELECT 'X' FROM Employee WHERE OrgID = P_OrgID AND EmpID = P_EmpID AND RowStatus = 'A'  
									AND Client_UUID IS NULL AND StatusCode = 'LEFT' AND IsArchived = 0 LIMIT 1) THEN
					BEGIN 
						IF NOT EXISTS(SELECT 'X' FROM AssetDetails WHERE OrgID = P_OrgID AND EmpID = P_EmpID LIMIT 1) THEN
						BEGIN 
							IF NOT EXISTS(SELECT 'X' FROM SimDetails WHERE OrgID = P_OrgID AND EmpID = P_EmpID LIMIT 1) THEN
							BEGIN 
--								START TRANSACTION;
--								SQL_SAFE_UPDATES := 0;
								UPDATE Employee
								SET 
                                ArchivedDate 	= CURRENT_DATE,
								IsArchived		= 1,
								Updated 		= NOW(),
								UpdatedBy 		= P_LoginID
								WHERE OrgID = P_OrgID AND EmpID = P_EmpID;
								
								IF NOT EXISTS(SELECT 'X' FROM EmployeeArchived_Logs WHERE OrgID = P_OrgID AND EmpID = P_EmpID LIMIT 1) THEN
								BEGIN
									INSERT INTO EmployeeArchived_Logs(EAL_UUID, EmpID, AssignDate, OrgID, CreatedBy, Created, RowStatus)
									VALUES 
									(UPPER(REPLACE(UUID(), '-','')), P_EmpID, NOW(3), P_OrgID, P_LoginID, NOW(3), 'A');
								END;
								ELSE 
								BEGIN
									INSERT INTO EmployeeArchived_Logs(EAL_UUID, EmpID, AssignDate, OrgID, CreatedBy, Created, RowStatus)
									SELECT UPPER(REPLACE(UUID(), '-','')), P_EmpID, NOW(3), P_OrgID, P_LoginID, NOW(3), 'A'
									FROM EmployeeArchived_Logs
									WHERE OrgID = P_OrgID AND EmpID = P_EmpID AND UnAssignDate IS NOT NULL
									ORDER BY EAL_ID DESC LIMIT 1;
								END;
								END IF;
                        
								INSERT INTO EmployeeArchived_Logs(EAL_UUID, EmpID, AssignDate, OrgID, CreatedBy, Created, RowStatus)
								VALUES 
                                (UPPER(REPLACE(UUID(), '-','')), P_EmpID, NOW(3), P_OrgID, P_LoginID, NOW(3), 'A');
								
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 153;
--								COMMIT;
							END;
							ELSE 
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 122;
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 121;
						END;
						END IF;
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 147;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 34;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;	

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Employee_Archive_ByID', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_employee_clientdetail(IN p_loginid character varying, IN p_orgid bigint, IN p_empid character varying, IN p_primaryclient_uuid character varying, IN p_client_uuid character varying, IN p_empclientid character varying, IN p_processheadid character varying, IN p_fleetcoordinatorid character varying, IN p_assigned_date character varying, IN p_statuscode character varying, IN p_statussubcode character varying, IN p_statusstartdate character varying, IN p_statusenddate character varying, IN p_subcodereason character varying, IN p_statusremarks character varying, IN p_lastlivedate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE
	V_OrgID 				BIGINT;
 	V_ECD_ID 				BIGINT;	
	V_ESH_ID 				BIGINT;
 	V_EC_UUID 				VARCHAR(50);
 	V_ES_UUID 				VARCHAR(50);
 	V_Client_UUID 			VARCHAR(50);
 	V_ProjectLiveDate		VARCHAR(50);
 	V_EmpClientID 			VARCHAR(50);
 	V_UnAssignDate 			VARCHAR(50);
 	V_AssignDate 			VARCHAR(50);
 	V_StatusCode 			VARCHAR(50);
 	V_StatusSubCode 		VARCHAR(50);
 	V_StartDate 			VARCHAR(50);
 	V_EndDate 				VARCHAR(50);
 	V_LastLiveDate 			VARCHAR(50);
 	V_SubCodeReason 		VARCHAR(300);
 	V_StatusRemarks 		VARCHAR(300);
    V_Flag					SMALLINT DEFAULT 0;
    V_StatusFlag			SMALLINT DEFAULT 0;
	v_handler_invoked TEXT;
	"ErrMsg" text;
BEGIN

	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN	
				IF EXISTS(SELECT 'X' FROM Employee WHERE EmpID = P_EmpID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
				BEGIN
					IF EXISTS(SELECT 'X' FROM PrimaryClientDetail WHERE PrimaryClient_UUID = P_PrimaryClient_UUID 
																	AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
					BEGIN
						IF EXISTS(SELECT 'X' FROM ClientDetail WHERE PrimaryClient_UUID = P_PrimaryClient_UUID 
											AND Client_UUID = P_Client_UUID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN
							
							IF EXISTS(SELECT 'X' FROM EmployeeClientDetails WHERE EmpID <> COALESCE(P_EmpID, '')
											AND EmpClientID = P_EmpClientID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 84;
							END;
							ELSE
							BEGIN
								SELECT Client_UUID, EmpClientID, ProjectLiveDate INTO V_Client_UUID, V_EmpClientID, V_ProjectLiveDate
								FROM Employee WHERE EmpID = P_EmpID AND OrgID = P_OrgID AND RowStatus = 'A' ORDER BY Created LIMIT 1;
										
								SELECT AssignDate, UnAssignDate INTO V_AssignDate, V_UnAssignDate
								FROM EmployeeClientDetails WHERE EmpID = P_EmpID AND OrgID = P_OrgID AND RowStatus = 'A' ORDER BY ECD_ID DESC LIMIT 1;

								
                                
								
								
								IF (COALESCE(V_EmpClientID, '') = '')	THEN 			
								BEGIN
--									START TRANSACTION;
									
									IF(COALESCE(V_Client_UUID, '') = '') THEN		
									BEGIN
--										SQL_SAFE_UPDATES := 0;
										UPDATE Employee
										SET 
										PrimaryClient_UUID	= P_PrimaryClient_UUID,
										Client_UUID			= P_Client_UUID,
										EmpClientID 		= P_EmpClientID,
										ProcessHeadID		= P_ProcessHeadID, 
										FleetCoordinatorID	= P_FleetCoordinatorID,
										ProjectLiveDate		= P_Assigned_Date
										WHERE EmpID = P_EmpID AND OrgID = P_OrgID;
										
										V_Flag := 1;  
									END;
									ELSE
									BEGIN
										SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 108;
									END;
									END IF;
									
									IF(V_Flag = 1) THEN
									BEGIN
--										SQL_SAFE_UPDATES := 0;
										UPDATE Employee
										SET FirstWorkingDate = CURRENT_DATE
										WHERE EmpID = P_EmpID AND OrgID = P_OrgID;

										V_EC_UUID := UPPER(REPLACE(UUID(), '-', ''));

										INSERT INTO EmployeeClientDetails(EC_UUID, EmpID, PrimaryClient_UUID, Client_UUID, EmpClientID, 
										AssignDate, OrgID, CreatedBy)
										VALUES
										(V_EC_UUID, P_EmpID, P_PrimaryClient_UUID, P_Client_UUID, P_EmpClientID, P_Assigned_Date, P_OrgID, P_LoginID);
										
--										SQL_SAFE_UPDATES := 0;
										UPDATE Employee
										SET
										StatusCode		= P_StatusCode,
										StatusSubCode	= CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusSubCode ELSE NULL END, 
										StatusRemarks	= CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusRemarks ELSE NULL END
										WHERE EmpID = P_EmpID;
										
										IF NOT EXISTS(SELECT 'X' FROM EmployeeStatus_Logs WHERE EmpID = P_EmpID AND RowStatus = 'A' AND OrgID = P_OrgID LIMIT 1) THEN
										BEGIN
											V_ES_UUID := UPPER(REPLACE(UUID(), '-', ''));
										
											INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, 
											StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
											VALUES
											(V_ES_UUID, P_EmpID, P_StatusCode, 
											CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusSubCode ELSE NULL END, P_StatusStartDate,
											CASE WHEN P_StatusCode = 'NOT_LIVE' AND P_StatusSubCode = 'VACATION' THEN P_StatusEndDate ELSE NULL END,
											P_LastLiveDate, CASE WHEN P_StatusSubCode = 'OTHERS' THEN P_SubCodeReason ELSE NULL END, 
											CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusRemarks ELSE NULL END, P_OrgID, P_LoginID);        
										END;
										ELSE 
										BEGIN
											SELECT StatusCode, StatusSubCode, StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks
											INTO V_StatusCode, V_StatusSubCode, V_StartDate, V_EndDate, V_LastLiveDate, V_SubCodeReason, V_StatusRemarks
											FROM EmployeeStatus_Logs WHERE EmpID = P_EmpID AND RowStatus = 'A' ORDER BY Created DESC LIMIT 1;
											
											IF((COALESCE(V_StatusCode, '') <> P_StatusCode) OR (COALESCE(V_StatusSubCode, '') <> P_StatusSubCode) 
											OR (COALESCE(V_StartDate, '') <> P_StatusStartDate) OR (COALESCE(V_EndDate, '') <> P_StatusEndDate)
											OR (COALESCE(V_SubCodeReason, '') <> P_SubCodeReason) OR (COALESCE(V_StatusRemarks, '') <> P_StatusRemarks)
											OR COALESCE(V_LastLiveDate, '') <> P_LastLiveDate) THEN
											BEGIN
												V_ES_UUID := UPPER(REPLACE(UUID(), '-', ''));
										
												INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, 
												StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
												VALUES
												(V_ES_UUID, P_EmpID, P_StatusCode, 
												CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusSubCode ELSE NULL END, P_StatusStartDate,
												CASE WHEN P_StatusCode = 'NOT_LIVE' AND P_StatusSubCode = 'VACATION' THEN P_StatusEndDate ELSE NULL END,
												P_LastLiveDate, CASE WHEN P_StatusSubCode = 'OTHERS' THEN P_SubCodeReason ELSE NULL END, 
												CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusRemarks ELSE NULL END, P_OrgID, P_LoginID);           
											END;
											END IF;
										END;
										END IF;
										
                                        UPDATE AssetDetails
                                        SET
                                        StatusCode 			= CASE WHEN P_StatusCode = 'LIVE' THEN 'UTILIZED' ELSE 'NON_UTILIZED' END,
                                        StatusSubCode 		= NULL,
										StatusAssignDate	= CURRENT_DATE,
										LastUpdated			= NOW(),
										UpdatedBy			= P_LoginID
                                        WHERE OrgID = P_OrgID AND EmpID = P_EmpID;
						
										INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, 
										StatusCode, StatusSubCode, StatusAssignDate, OrgID, CreatedBy)
										SELECT UPPER(REPLACE(UUID(), '-', '')), A.AssetID, 'VEHICLE', 
										A.StatusCode, A.StatusSubCode, CURRENT_DATE, P_OrgID, P_LoginID
										FROM AssetDetails A
                                        INNER JOIN AssetStatus_Logs AL ON AL.AssetID = A.AssetID
										WHERE  A.OrgID = P_OrgID AND A.EmpID = P_EmpID 
                                        AND ((AL.StatusCode <> A.StatusCode) OR (AL.StatusSubCode <> A.StatusSubCode))
										ORDER BY ASL_ID DESC LIMIT 1; 
                                        
										SELECT sts, CASE WHEN COALESCE(V_EC_UUID, '') = '' THEN 'Updated Sucessfully' ELSE msg END AS msg, 
                                        V_EC_UUID AS employee_client_uuid 
										FROM StatusMessage as s WHERE sm_ID = 102;
									END;
									END IF; 
									COMMIT;
								END;
								ELSE 
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 108;
								END;
								END IF;                              
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 82;
						END;
						END IF;
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 78;
					END;
					END IF;
				END;
                ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 34;
                END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

									
                      
    EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Employee_ClientDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;                      
                                


    
			


            
            
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_employees_archive_sj(IN p_empids json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor, INOUT cur3 refcursor DEFAULT 'cur3'::refcursor, INOUT cur4 refcursor DEFAULT 'cur4'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 	BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	
    
--	DROP TEMPORARY TABLE IF EXISTS TempEmpIDArchived;
--	CREATE TEMPORARY TABLE TempEmpIDArchived
--	SELECT EmpID FROM LATERAL ( SELECT (json_data->>')::VARCHAR(3000) AS EmpIDFROM (SELECT JSONB_PATH_QUERY(P_EmpIDs::JSONB, "$[*]") json_data) t)jt;
	
	DROP TABLE IF EXISTS TempEmpIDArchived;

	CREATE TEMP TABLE TempEmpIDArchived AS
	SELECT jsonb_array_elements_text(P_EmpIDs::jsonb) AS EmpID;

	DROP  TABLE IF EXISTS TempEmpIDsArchive;
	CREATE Temp TABLE TempEmpIDsArchive
	AS SELECT TE.EmpID, E.OrgID, E.CreatedBy
	FROM TempEmpIDArchived TE
	LEFT JOIN Employee E ON E.EmpID = TE.EmpID AND E.RowStatus = 'A'
	WHERE E.StatusCode = 'LEFT' AND E.Client_UUID IS NULL AND E.IsArchived = 0
    AND NOT EXISTS(SELECT 1 FROM AssetDetails A WHERE A.EmpID = E.EmpID)
    AND NOT EXISTS(SELECT 1 FROM SimDetails S WHERE S.EmpID = E.EmpID);
	
--	START TRANSACTION;
--	SQL_SAFE_UPDATES := 0;
	UPDATE Employee E
	SET 
    ArchivedDate 	= CURRENT_DATE,
	IsArchived	= 1,
	Updated 		= NOW(),
	E.UpdatedBy 	= TE.CreatedBy
	FROM TempEmpIDsArchive TE WHERE TE.EmpID = E.EmpID;
	
	INSERT INTO EmployeeArchived_Logs(EAL_UUID, EmpID, AssignDate, OrgID, CreatedBy, Created, RowStatus)
	SELECT UPPER(REPLACE(UUID(), '-','')), TE.EmpID, NOW(), TE.OrgID, TE.CreatedBy, NOW(3), 'A'
	FROM TempEmpIDsArchive TE
	WHERE NOT EXISTS (SELECT 1 FROM EmployeeArchived_Logs EA WHERE EA.EmpID = TE.EmpID)
    OR NOT EXISTS (SELECT 1 FROM EmployeeArchived_Logs EA WHERE EA.EmpID = TE.EmpID AND EA.UnAssignDate IS NULL);
    
	OPEN cur3 FOR SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 153;
--	COMMIT;
    
	OPEN cur4 FOR SELECT EmpID AS employee_id, 'Cannot Archive the Employee' AS remarks 
	FROM TempEmpIDArchived
	WHERE EmpID NOT IN (SELECT EmpID FROM TempEmpIDsArchive);

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Employees_Archive_SJ', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_pre_employee_archive_byid(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 	BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	
    
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE OrgID = P_OrgID 
								AND ProcessID = P_ProcessID AND EmpID IS NULL AND IsArchived = 0 LIMIT 1) THEN
				BEGIN 
					IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE OrgID = P_OrgID 
									AND ProcessID = P_ProcessID AND EmpID IS NULL AND LeftStageID IS NOT NULL LIMIT 1) 
						OR EXISTS (SELECT 'X' FROM Pre_DrivingLicense WHERE OrgID = P_OrgID 
									AND ProcessID = P_ProcessID AND LeftStageID IS NOT NULL LIMIT 1) THEN
					BEGIN
--						START TRANSACTION;
--						SQL_SAFE_UPDATES := 0;
						UPDATE Pre_VisaDetails
						SET 
                        ArchivedDate 	= CURRENT_DATE,
						IsArchived		= 1,
						Updated 		= NOW(),
						UpdatedBy 		= P_LoginID
						WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID;
							
						IF NOT EXISTS(SELECT 'X' FROM Pre_EmployeeArchived_Logs WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID LIMIT 1) THEN
                        BEGIN
							INSERT INTO Pre_EmployeeArchived_Logs(PAL_UUID, ProcessID, AssignDate, OrgID, CreatedBy, Created, RowStatus)
							VALUES 
							(UPPER(REPLACE(UUID(), '-','')), P_ProcessID, NOW(3), P_OrgID, P_LoginID, NOW(3), 'A');
						END;
                        ELSE 
                        BEGIN
							INSERT INTO Pre_EmployeeArchived_Logs(PAL_UUID, ProcessID, AssignDate, OrgID, CreatedBy, Created, RowStatus)
							SELECT UPPER(REPLACE(UUID(), '-','')), P_ProcessID, NOW(3), P_OrgID, P_LoginID, NOW(3), 'A'
							FROM Pre_EmployeeArchived_Logs
							WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID AND UnAssignDate IS NOT NULL
							ORDER BY PAL_ID DESC LIMIT 1;
                        END;
						END IF;
                        
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 153;
--						COMMIT;
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 148;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;	

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Pre_Employee_Archive_ByID', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_pre_employees_archive_sj(IN p_processids json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor, INOUT cur3 refcursor DEFAULT 'cur3'::refcursor, INOUT cur4 refcursor DEFAULT 'cur4'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 	BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN


    
--	DROP TEMPORARY TABLE IF EXISTS TempProcessIDArchived;
--	CREATE TEMPORARY TABLE TempProcessIDArchived
--	SELECT ProcessID FROM LATERAL ( SELECT (json_data->>')::VARCHAR(3000) AS ProcessIDFROM (SELECT JSONB_PATH_QUERY(P_ProcessIDs::JSONB, "$[*]") json_data) t)jt;
	
	DROP TABLE IF EXISTS TempProcessIDArchived;

	CREATE TEMP TABLE TempProcessIDArchived AS
	SELECT jsonb_array_elements_text(P_ProcessIDs::jsonb) AS ProcessID;

	DROP  TABLE IF EXISTS TempProcessIDsArchive;
	CREATE TEMP TABLE TempProcessIDsArchive
	AS SELECT TE.ProcessID, PV.OrgID, PV.CreatedBy
	FROM TempProcessIDArchived TE
	LEFT JOIN Pre_VisaDetails PV ON PV.ProcessID = TE.ProcessID AND PV.RowStatus = 'A'
	LEFT JOIN Pre_DrivingLicense PD ON PD.ProcessID = TE.ProcessID AND PD.RowStatus = 'A'
	WHERE PV.EmpID IS NULL AND PV.IsArchived = 0 AND (PV.LeftStageID IS NOT NULL OR PD.LeftStageID IS NOT NULL);
    
--	START TRANSACTION;
--	SQL_SAFE_UPDATES := 0;
	UPDATE Pre_VisaDetails PV
	SET 
    ArchivedDate 	= CURRENT_DATE,
	IsArchived		= 1,
	Updated 			= NOW(),
	PV.UpdatedBy 		= TE.CreatedBy
	FROM TempProcessIDsArchive TE WHERE TE.ProcessID = PV.ProcessID;
	
	INSERT INTO Pre_EmployeeArchived_Logs(PAL_UUID, ProcessID, AssignDate, OrgID, CreatedBy, Created, RowStatus)
	SELECT UPPER(REPLACE(UUID(), '-','')), TE.ProcessID, NOW(3), TE.OrgID, TE.CreatedBy, NOW(3), 'A'
	FROM TempProcessIDsArchive TE
	WHERE NOT EXISTS (SELECT 1 FROM Pre_EmployeeArchived_Logs EA WHERE EA.ProcessID = TE.ProcessID)
    OR NOT EXISTS (SELECT 1 FROM Pre_EmployeeArchived_Logs EA WHERE EA.ProcessID = TE.ProcessID AND EA.UnAssignDate IS NULL);
    
	OPEN cur3 FOR SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 153;
	COMMIT;
    
	OPEN cur4 FOR SELECT ProcessID AS process_id, 'Cannot Archive this ProcessID' AS remarks 
	FROM TempProcessIDArchived
	WHERE ProcessID NOT IN (SELECT ProcessID FROM TempProcessIDsArchive);


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Pre_Employees_Archive_SJ', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_sim_excel(IN p_loginid character varying, IN p_orgid bigint, IN p_assignsims json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor, INOUT cur3 refcursor DEFAULT 'cur3'::refcursor, INOUT cur4 refcursor DEFAULT 'cur4'::refcursor)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE 
	V_OrgID BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
    
	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
--				DROP TEMPORARY TABLE IF EXISTS TempAssigningSimExcel;
--				CREATE TEMPORARY TABLE TempAssigningSimExcel
--				SELECT JT.Employee_ID, Mobile_Number, Assign_Date
--                FROM LATERAL
--				( SELECT
--							(json_data->>')::VARCHAR(50) AS Employee_ID,
--						(json_data->>')::VARCHAR(50) AS Mobile_Number,
--							(json_data->>')::VARCHAR(50) AS Assign_Date
--FROM (SELECT JSONB_PATH_QUERY(P_AssignSims::JSONB, "$[*]") json_data) t) AS JT;
--
--				
--
--				DROP TEMPORARY TABLE IF EXISTS TempSimAssignExcel;
--				CREATE TEMPORARY TABLE TempSimAssignExcel
--				OPEN cur2 FOR SELECT * FROM 
--				(
--					SELECT DISTINCT T.Employee_ID, T.Mobile_Number, T.Assign_Date, S.SimID AS Asset_ID
--					FROM TempAssigningSimExcel T
--					LEFT JOIN SimDetails S ON S.SimMobileNum = T.Mobile_Number
--					WHERE S.OrgID = P_OrgID AND S.EmpID IS NULL 							
--					AND T.Employee_ID IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID
--                    AND RowStatus = 'A' AND StatusCode NOT IN ('LEFT', 'ABSCONDED'))
--					AND (S.EmpID IS NULL OR NOT (T.Mobile_Number = S.SimMobileNum AND T.Employee_ID = S.EmpID))
--				)TE
--				WHERE Employee_ID IS NULL 
--				OR (Employee_ID NOT IN (SELECT EmpID FROM SimDetails WHERE OrgID = P_OrgID AND EmpID IS NOT NULL));
--				
--				

				DROP TABLE IF EXISTS TempAssigningSimExcel;

				CREATE TEMP TABLE TempAssigningSimExcel AS
				SELECT
				    employee_id AS Employee_ID,
				    mobile_number AS Mobile_Number,
				    assign_date AS Assign_Date
				FROM jsonb_to_recordset(P_AssignSims::jsonb) AS JT(
				    employee_id VARCHAR(50),
				    mobile_number VARCHAR(50),
				    assign_date VARCHAR(50)
				);
				
				
				DROP  TABLE IF EXISTS TempEmployeeAssignDetailsExcel;
				CREATE TEMP TABLE TempEmployeeAssignDetailsExcel(employee_id VARCHAR(50), remarks VARCHAR(100));
				
				INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
				SELECT Employee_ID, 'Invalid EmployeeID' FROM TempAssigningSimExcel 
				WHERE Employee_ID NOT IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A');
				
				INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
				SELECT Employee_ID, 'Sim does not exists' FROM TempAssigningSimExcel 
				WHERE Mobile_Number NOT IN (SELECT SimMobileNum FROM SimDetails WHERE OrgID = P_OrgID);
				
				INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
				SELECT Employee_ID, 'This Employee already has a Sim' FROM TempAssigningSimExcel
				WHERE Employee_ID IN (SELECT EmpID FROM SimDetails WHERE OrgID = P_OrgID);
				
				INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
				SELECT Employee_ID, 'This Sim is already assigned to same employee' 
				FROM TempAssigningSimExcel T
				LEFT JOIN SimDetails S ON S.SimMobileNum = T.Mobile_Number
				WHERE T.Employee_ID = S.EmpID AND S.OrgID = P_OrgID;
				
--				START TRANSACTION;
--				SQL_SAFE_UPDATES := 0;
				UPDATE SimDetails S
				SET 
				EmpID 		= TS.Employee_ID,
				AssignDate	= CASE WHEN TS.Assign_Date IS NULL THEN CURRENT_DATE ELSE TS.Assign_Date END
				FROM TempSimAssignExcel TS WHERE TS.Mobile_Number = S.SimMobileNum 
				AND S.OrgID = P_OrgID AND S.EmpID IS NULL;
				
				
				INSERT INTO EmployeeAsset_History(EmpAsset_UUID, AssetType, AssetID, EmpID, 
				AssignDate, Created, CreatedBy, OrgID, F_Status)
				SELECT UPPER(REPLACE(UUID(), '-', '')), 'SIM', TS.Asset_ID, TS.Employee_ID, 
				CASE WHEN TS.Assign_Date IS NULL THEN CURRENT_DATE ELSE TS.Assign_Date END, NOW(3), P_LoginId, P_OrgId, 1
				FROM TempSimAssignExcel TS
				INNER JOIN SimDetails S ON S.SimMobileNum = TS.Mobile_Number	
				WHERE S.OrgID = P_OrgID; 	
				
				
				
				OPEN cur3 FOR SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
--				COMMIT;
					
				INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
				SELECT Employee_ID, 'This Sim is already assigned to another employee' 
				FROM TempAssigningSimExcel T
				WHERE T.Mobile_Number IN (SELECT SimMobileNum 
				FROM SimDetails S WHERE OrgID = P_OrgID AND EmpID IS NOT NULL AND S.EmpID <> T.Employee_ID);
				
				OPEN cur4 FOR SELECT employee_id, MIN(remarks) AS remarks
				FROM TempEmployeeAssignDetailsExcel
				GROUP BY employee_id
				ORDER BY employee_id;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 37;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Sim_Excel', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


					
					
                    

                    
                  

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_vehicle_documents(IN p_loginid character varying, IN p_orgid bigint, IN p_vehicleid character varying, IN p_filetype character varying, IN p_assignassetdocs json, IN p_previousvalues json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
    
	DECLARE 
	V_OrgID 	BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM AssetDetails WHERE AssetID = P_VehicleID AND OrgId = P_OrgId LIMIT 1) THEN
				BEGIN
					IF (P_PreviousValues IS NULL) THEN
                    BEGIN
						IF (P_FileType = 'ASSIGN_VEHICLE_DOCUMENTS') THEN
						BEGIN
							IF (COALESCE(P_AssignAssetDocs, '') <> '') THEN
							BEGIN
								DELETE FROM AssetDocuments WHERE AssetID = P_VehicleID AND AssetFileType = 'ASSIGN_VEHICLE_DOCUMENTS';
			
--								DROP TEMPORARY TABLE IF EXISTS TempUnassignAssetDocs;
--								CREATE TEMPORARY TABLE TempUnassignAssetDocs
--								SELECT UPPER(REPLACE(UUID(), '-','')) AS ASD_UUID, DocPath FROM LATERAL
--								(
-- SELECT (json_data->>')::VARCHAR(1000) AS DocPath
--								FROM (SELECT JSONB_PATH_QUERY(P_AssignAssetDocs::JSONB, "$[*]") json_data) t)jt;    

								 

								DROP TABLE IF EXISTS TempUnassignAssetDocs;

								CREATE TEMP TABLE TempUnassignAssetDocs AS
								SELECT 
								    upper(replace(gen_random_uuid()::text,'-','')) AS ASD_UUID,
								    jsonb_array_elements_text(P_AssignAssetDocs::jsonb) AS DocPath;   

                    								
								INSERT INTO AssetDocuments(ASD_UUID, AssetID, AssetDocType, AssetFileType, DocPath, CreatedBy, OrgID)
								SELECT ASD_UUID, P_VehicleID, 'VEHICLE', 'ASSIGN_VEHICLE_DOCUMENTS', DocPath, P_LoginId, P_OrgId 
								FROM TempUnassignAssetDocs;
								
								SELECT s.sts, s.msg INTO sts, msg, P_VehicleID AS assetid FROM StatusMessage as s WHERE sm_Id = 1; 
							END;
							END IF;
						END;
						ELSE IF (P_FileType = 'UNASSIGN_VEHICLE_DOCUMENTS') THEN
						BEGIN
							IF (COALESCE(P_AssignAssetDocs, '') <> '') THEN
							BEGIN
								DELETE FROM AssetDocuments WHERE AssetID = P_VehicleID AND AssetFileType = 'UNASSIGN_VEHICLE_DOCUMENTS';
			
								DROP TABLE IF EXISTS TempAssetOldValues;
								CREATE TEMP TABLE TempAssetOldValues AS
								SELECT
								    AssetID,
								    AssetType,
								    LeasePartner,
								    MakeValue,
								    VehicleCity,
								    BoxStatus,
								    ChassisNumber,
								    LeaseAgreementNum,
								    ClientID,
								    VehicleNumber,
								    LeaseStartDate,
								    LeaseEndDate
								FROM jsonb_to_recordset(P_PreviousValues::jsonb) AS JT1(
								    AssetID VARCHAR(100),
								    AssetType VARCHAR(50),
								    LeasePartner VARCHAR(100),
								    MakeValue VARCHAR(50),
								    VehicleCity VARCHAR(50),
								    BoxStatus VARCHAR(100),
								    ChassisNumber VARCHAR(100),
								    LeaseAgreementNum VARCHAR(20),
								    ClientID VARCHAR(50),
								    VehicleNumber VARCHAR(50),
								    LeaseStartDate VARCHAR(100),
								    LeaseEndDate VARCHAR(100)
								);
--								DROP TEMPORARY TABLE IF EXISTS TempUnassignAssetDocs;
--								CREATE TEMPORARY TABLE TempUnassignAssetDocs
--								OPEN cur3 FOR SELECT UPPER(REPLACE(UUID(), '-','')) AS ASD_UUID, DocPath FROM LATERAL
--								(
-- SELECT (json_data->>')::VARCHAR(1000) AS DocPath
--								FROM (SELECT JSONB_PATH_QUERY(P_AssignAssetDocs::JSONB, "$[*]") json_data) t)jt;                            
--								
								INSERT INTO AssetDocuments(ASD_UUID, AssetID, AssetDocType, AssetFileType, DocPath, CreatedBy, OrgID)
								SELECT ASD_UUID, P_VehicleID, 'VEHICLE', 'UNASSIGN_VEHICLE_DOCUMENTS', DocPath, P_LoginId, P_OrgId 
								FROM TempUnassignAssetDocs;
								
								SELECT s.sts, s.msg INTO sts, msg, P_VehicleID AS assetid FROM StatusMessage as s WHERE sm_Id = 1; 
							END;
							END IF;
						END;
                        ELSE 
                        BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 59;
                        END;
						END IF;
						END IF;
					END;
					ELSE 
					BEGIN  
--						DROP TEMPORARY TABLE IF EXISTS TempAssetOldValues;
--						CREATE TEMPORARY TABLE TempAssetOldValues
--                        OPEN cur6 FOR SELECT AssetID, AssetType, LeasePartner, MakeValue, VehicleCity, BoxStatus, ChassisNumber, 
--						LeaseAgreementNum, ClientID, VehicleNumber, LeaseStartDate, LeaseEndDate
--                        FROM LATERAL
--						( SELECT
--												(json_data->>')::VARCHAR(100) AS AssetID,
--											(json_data->>')::VARCHAR(50) AS AssetType,
--										(json_data->>')::VARCHAR(100) AS LeasePartner,
--											(json_data->>')::VARCHAR(50) AS MakeValue,
--											(json_data->>')::VARCHAR(50) AS VehicleCity,
--											(json_data->>')::VARCHAR(100) AS BoxStatus,
--										(json_data->>')::VARCHAR(100) AS ChassisNumber,
--									(json_data->>')::VARCHAR(20) AS LeaseAgreementNum,
--											(json_data->>')::VARCHAR(50) AS ClientID,
--							 			(json_data->>')::VARCHAR(50) AS VehicleNumber,
--										(json_data->>')::VARCHAR(100) AS LeaseStartDate,
--										(json_data->>')::VARCHAR(100) AS LeaseEndDate 
--						FROM (SELECT JSONB_PATH_QUERY(P_PreviousValues::JSONB, "$[*]") json_data) t) AS JT1;
--                        
						UPDATE AssetDetails A  
						SET 
						AssetID				= TA.AssetID,			
						AssetType				= TA.AssetType,			
						LeasePartner			= TA.LeasePartner,		
						MakeValue				= TA.MakeValue,	
						VehicleCity			= TA.VehicleCity,		
						BoxStatus				= TA.BoxStatus,		
						ChassisNumber			= TA.ChassisNumber,		
						LeaseAgreementNum		= TA.LeaseAgreementNum,	
						ClientID				= TA.ClientID,
						VehicleNumber 		= TA.VehicleNumber, 		
						LeaseStartDate		= TA.LeaseStartDate,		
						LeaseEndDate			= TA.LeaseEndDate
						FROM TempAssetOldValues TA WHERE A.AssetID = TA.AssetID
						AND A.AssetID = P_AssetID AND A.OrgId = P_OrgId; 
          
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 2;
					END;
					END IF;    
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 36;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Vehicle_Documents', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_assign_vehicle_excel(IN p_loginid character varying, IN p_orgid bigint, IN p_assignvehicles json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE 
	V_OrgID 				BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
    
	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
--				DROP TEMPORARY TABLE IF EXISTS TempAssigningVehicleExcel;
--				CREATE TEMPORARY TABLE TempAssigningVehicleExcel
--				SELECT JT.Employee_ID, Vehicle_Number, Assign_Date
--                FROM LATERAL
--				( SELECT
--							(json_data->>')::VARCHAR(50) AS Employee_ID,
--						(json_data->>')::VARCHAR(50) AS Vehicle_Number,
--							(json_data->>')::VARCHAR(50) AS Assign_Date
--FROM (SELECT JSONB_PATH_QUERY(P_AssignVehicles::JSONB, "$[*]") json_data) t) AS JT;
--
--			
					DROP TABLE IF EXISTS TempAssigningVehicleExcel;
	
					CREATE TEMP TABLE TempAssigningVehicleExcel AS
					SELECT
					    employee_id AS Employee_ID,
					    vehicle_number AS Vehicle_Number,
					    assign_date AS Assign_Date
					FROM jsonb_to_recordset(P_AssignVehicles::jsonb) AS JT(
					    employee_id VARCHAR(50),
					    vehicle_number VARCHAR(50),
					    assign_date VARCHAR(50)
					);			
				
				
				
                    DROP  TABLE IF EXISTS TempVehicleAssignExcel;
					CREATE TEMP TABLE TempVehicleAssignExcel
                    AS SELECT * FROM 
                    (
						SELECT DISTINCT T.Employee_ID, T.Vehicle_Number, T.Assign_Date, A.AssetID AS Asset_ID
                        FROM TempAssigningVehicleExcel T
						LEFT JOIN AssetDetails A ON A.VehicleNumber = T.Vehicle_Number
                        WHERE A.OrgID = P_OrgID AND A.EmpID IS NULL 							
                        AND T.Employee_ID IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID 
                        AND RowStatus = 'A' AND StatusCode NOT IN ('LEFT', 'ABSCONDED'))
                        AND (A.EmpID IS NULL OR NOT (T.Vehicle_Number = A.VehicleNumber AND T.Employee_ID = A.EmpID))
					)TE
                    WHERE Employee_ID IS NULL 
                    OR (Employee_ID NOT IN (SELECT EmpID FROM AssetDetails WHERE OrgID = P_OrgID AND EmpID IS NOT NULL));
                    
					
                    
                  
					DROP TABLE IF EXISTS TempEmployeeAssignDetailsExcel;
					CREATE TEMP TABLE TempEmployeeAssignDetailsExcel(employee_id VARCHAR(50), remarks VARCHAR(100));
                    
                    INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
				    SELECT Employee_ID, 'Invalid EmployeeID' FROM TempAssigningVehicleExcel 
                    WHERE Employee_ID NOT IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A');
                    
                    INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
				    SELECT Employee_ID, 'Cannot assign the asset as employee already Left or Absconded' FROM TempAssigningVehicleExcel 
                    WHERE Employee_ID IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID 
                    AND RowStatus = 'A' AND StatusCode IN ('LEFT', 'ABSCONDED'));
					
                    INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
				    SELECT Employee_ID, 'Vehicle does not exists' FROM TempAssigningVehicleExcel 
                    WHERE Vehicle_Number NOT IN (SELECT VehicleNumber FROM AssetDetails WHERE OrgID = P_OrgID);
					
                    INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
                    SELECT Employee_ID, 'This Employee already has a Vehicle' FROM TempAssigningVehicleExcel
                    WHERE Employee_ID IN (SELECT EmpID FROM AssetDetails WHERE OrgID = P_OrgID);
                    
					INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
                    SELECT Employee_ID, 'This vehicle is already assigned to same employee' 
                    FROM TempAssigningVehicleExcel T
                    LEFT JOIN AssetDetails A ON A.VehicleNumber = T.Vehicle_Number
                    WHERE T.Employee_ID = A.EmpID AND A.OrgID = P_OrgID;
                    
					
					
--						START TRANSACTION;
--                        SQL_SAFE_UPDATES := 0;
--						UPDATE AssetDetails A
--                        SET 
--						StatusCode 		= CASE WHEN E.StatusCode = 'LIVE' THEN 'UTILIZED' ELSE 'NON_UTILIZED' END,
--                        StatusSubCode		= NULL,
--                        EmpID 			= TA.Employee_ID,
--						AssignDate		= CASE WHEN TA.Assign_Date IS NULL THEN CURRENT_DATE ELSE TA.Assign_Date END
--                        FROM TempVehicleAssignExcel TA WHERE TA.Vehicle_Number = A.VehicleNumber 
--                        LEFT JOIN Employee E ON E.EmpID = TA.Employee_ID AND E.RowStatus = 'A'
--						AND A.OrgID = P_OrgID AND A.EmpID IS NULL;

						UPDATE AssetDetails A
						SET 
						    StatusCode = CASE 
						                    WHEN E.StatusCode = 'LIVE' THEN 'UTILIZED' 
						                    ELSE 'NON_UTILIZED' 
						                 END,
						    StatusSubCode = NULL,
						    EmpID = TA.Employee_ID,
						    AssignDate = COALESCE(TA.Assign_Date, CURRENT_DATE)
						FROM TempVehicleAssignExcel TA
						LEFT JOIN Employee E 
						    ON E.EmpID = TA.Employee_ID 
						    AND E.RowStatus = 'A'
						WHERE TA.Vehicle_Number = A.VehicleNumber
						AND A.OrgID = P_OrgID
						AND A.EmpID IS NULL;
                        
						
						INSERT INTO EmployeeAsset_History(EmpAsset_UUID, AssetType, AssetID, EmpID, AssignLocation, 
                        AssignDate, Created, CreatedBy, OrgID, F_Status)
						SELECT UPPER(REPLACE(UUID(), '-', '')), 'VEHICLE', TA.Asset_ID, TA.Employee_ID, A.Location, 
                        CASE WHEN TA.Assign_Date IS NULL THEN CURRENT_DATE ELSE TA.Assign_Date END, NOW(3), P_LoginId, P_OrgId, 1
                        FROM TempVehicleAssignExcel TA
						INNER JOIN AssetDetails A ON A.VehicleNumber = TA.Vehicle_Number AND A.EmpID = TA.Employee_ID
                        WHERE A.OrgID = P_OrgID AND TA.Employee_ID NOT IN 
                        (SELECT EmpID FROM EmployeeAsset_History WHERE OrgID = P_OrgID AND UnAssignDate IS NULL);			
                        
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
--						COMMIT;

					
					
                    
                    
					INSERT INTO TempEmployeeAssignDetailsExcel(employee_id, remarks)
                    SELECT Employee_ID, 'This vehicle is already assigned to another employee' 
                    FROM TempAssigningVehicleExcel T
                    WHERE T.Vehicle_Number IN (SELECT VehicleNumber 
                    FROM AssetDetails A WHERE OrgID = P_OrgID AND EmpID IS NOT NULL AND A.EmpID <> T.Employee_ID);
                    
					SELECT employee_id, MIN(remarks) AS remarks
					FROM TempEmployeeAssignDetailsExcel
					GROUP BY employee_id
                    ORDER BY employee_id;
                END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 37;
				END;
				END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Assign_Vehicle_Excel', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    

                    
                  

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_clientdetail_logo(IN p_loginid character varying, IN p_orgid bigint, IN p_clientid character varying, IN p_logopath character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
  
	DECLARE 
	V_OrgID 	BIGINT;
    V_OrgCode	VARCHAR(50);
    V_LogoPath	VARCHAR(300);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
	SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgId = P_OrgId;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN  
				IF EXISTS(SELECT 'X' FROM ClientDetail WHERE Client_UUID = P_ClientID AND RowStatus = 'A' LIMIT 1) THEN
				BEGIN
					SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1;
					SELECT LogoPath INTO V_LogoPath FROM ClientDetail WHERE Client_UUID = P_ClientID AND RowStatus = 'A' LIMIT 1;
			
--					SQL_SAFE_UPDATES := 0;					
					UPDATE ClientDetail
					SET LogoPath = P_LogoPath
					WHERE Client_UUID = P_ClientID;
						
					SELECT sts, (CASE WHEN COALESCE(V_LogoPath, '') = '' THEN msg ELSE 'Updated Successfully' END) AS msg, 
					P_OrgID AS orgid, V_OrgCode AS orgcode
					FROM StatusMessage as s WHERE sm_Id = 1;
				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 12;
				END;
				END IF;
				
            
     
    
	
		
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_ClientDetail_Logo', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_clientgroupdetails(IN p_loginid character varying, IN p_orgid bigint, IN p_clientgroupname character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE 
	V_OrgID 				BIGINT;
 	V_ClientGroup_UUID 		VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	

	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN 
				IF NOT EXISTS(SELECT 'X' FROM ClientGroupDetails WHERE ClientGroupName = P_ClientGroupName LIMIT 1) THEN
				BEGIN  
					V_ClientGroup_UUID := UPPER(REPLACE(UUID(), '-', ''));
	
					INSERT INTO ClientGroupDetails(ClientGroup_UUID, ClientGroupName, Created, CreatedBy, OrgID)
					VALUES
					(V_ClientGroup_UUID, P_ClientGroupName, NOW(3), P_LoginID, P_OrgID);
					
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 142;
                    OPEN cur2 FOR SELECT V_ClientGroup_UUID AS clientgroup_id;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 141;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_ClientGroupDetails', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
					
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employee_complete_detail_v2(IN p_empid character varying, IN p_loginid character varying, IN p_orgid bigint, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_RoleID 				VARCHAR(64);
    V_EmpID 				VARCHAR(50);
 	V_EmailID 				VARCHAR(64);
 	V_OLD_PASSPORT_PATH 	VARCHAR(50);
    V_NEW_PASSPORT_PATH 	VARCHAR(50);
    V_VISA_PATH 			VARCHAR(50);
    V_DRIVING_LICENSE_PATH 	VARCHAR(50);
    V_OLD_PASSPORT_TYPE 	VARCHAR(50);
    V_NEW_PASSPORT_TYPE 	VARCHAR(50);
    V_VISA_TYPE 			VARCHAR(50);
    V_DRIVING_LICENSE_TYPE 	VARCHAR(50);
    V_OLD_PPNo				VARCHAR(100);
    V_NEW_PPNo				VARCHAR(100);
    V_VisaId				VARCHAR(100);
    V_DLNo					VARCHAR(100);  
    
	 V_IMAGE_PATH			VARCHAR(100);  
	 V_EMIRATESID_TYPE		VARCHAR(100);  
	 V_EMID					VARCHAR(100);
	 v_handler_invoked TEXT;
	 "ErrMsg" text;

BEGIN  
    
	
	
	V_OLD_PASSPORT_TYPE := "OLD_PASSPORT";
	V_NEW_PASSPORT_TYPE := "NEW_PASSPORT";
	V_VISA_TYPE := "VISA";
	V_DRIVING_LICENSE_TYPE := "DRIVING_LICENSE";
    V_EMIRATESID_TYPE := "EMIRATESID";
    
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId AND OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
				START TRANSACTION;
                SELECT EmpID, RoleID, EmailID INTO V_EmpID, V_RoleID, V_EmailID FROM Tmp_Employee WHERE EmpID = P_EmpID AND RowStatus = 'A' LIMIT 1;
                
				IF (COALESCE(V_EmpID, '') <> '') THEN
				BEGIN
					IF NOT EXISTS(SELECT 'X' FROM Employee WHERE EmpID = P_EmpID AND RowStatus = 'A' LIMIT 1) THEN
					BEGIN
						INSERT INTO Employee(Emp_UUID, EmpID, EName, DOB, MaritalStatus, EmailID, Nationality, 
						 Designation, ZipCode, Address1, Address2, CreatedBy, StepStatus, OrgID,
                         Office_CountryCode, Office_ContactNo, Office_AlternateNo, Permanent_CountryCode, 
                         Permanent_ContactNo, Permanent_AlternateNo, Emp_Master_RefID, State, Sponsor, EmpClientID)
						SELECT Emp_UUID, EmpID, EName, DOB, MaritalStatus, EmailID, Nationality, 
						 Designation, ZipCode, Address1, Address2, CreatedBy, StepStatus, OrgID,
                         Office_CountryCode, Office_ContactNo, Office_AlternateNo, Permanent_CountryCode, 
                         Permanent_ContactNo, Permanent_AlternateNo, Emp_Master_RefID, State, Sponsor, ClientID
                        FROM Tmp_Employee WHERE EmpID = P_EmpID;				
					END;
					ELSE
					BEGIN
--						SQL_SAFE_UPDATES := 0;
						UPDATE Employee E
						SET	
						EName 					= TE.EName, 		
						DOB 						= TE.DOB,		
						MaritalStatus				= TE.MaritalStatus,
						Nationality				= TE.Nationality,
						Designation   			= TE.Designation,
						ZipCode					= TE.ZipCode,
						Address1					= TE.Address1,
						Address2					= TE.Address2,
						UpdatedBy     			= P_LoginId,
						Updated					= NOW(),
                        E.Office_CountryCode 		= TE.Office_CountryCode,
                        E.Office_ContactNo 			= TE.Office_ContactNo,
                        E.Office_AlternateNo 		= TE.Office_AlternateNo,
                        E.Permanent_CountryCode 	= TE.Permanent_CountryCode,
                        E.Emp_Master_RefID 			= TE.Emp_Master_RefID,
                        E.Permanent_ContactNo  		= TE.Permanent_ContactNo,
                        E.Permanent_AlternateNo 	= TE.Permanent_AlternateNo,
                        E.State                     = TE.State,
                        E.Sponsor					= TE.Sponsor,
                        E.EmpClientID					= TE.ClientID
						FROM Tmp_Employee TE WHERE E.EmpID = TE.EmpID
						AND E.EmpID	= P_EmpID AND RowStatus = 'A';
					END;
					END IF;
				
			 	
                    		
					SELECT ImagePath, PPNo INTO  V_OLD_PASSPORT_PATH, V_OLD_PPNo FROM Passport 
					WHERE EmpID = P_EmpID AND PassportStatusType = 'O' 
					AND ImagePath NOT IN (SELECT ImagePath FROM Tmp_Passport WHERE EmpID = P_EmpID AND PassportStatusType = 'O');
                        
					IF EXISTS(SELECT 'X' FROM Tmp_Passport WHERE EmpID = P_EmpID AND PassportStatusType = 'O' LIMIT 1) THEN
					BEGIN
						IF NOT EXISTS(SELECT 'X' FROM Passport WHERE EmpID = P_EmpID AND PassportStatusType = 'O' LIMIT 1) THEN
						BEGIN
							INSERT INTO Passport(EmpID, RawData, PName, PPNo, IssueDate, ExpiryDate, ImagePath, PassportStatusType, CreatedBy, OrgID, DOB, Address )
							SELECT EmpID, RawData, PName, PPNo, IssueDate, ExpiryDate, ImagePath, PassportStatusType, CreatedBy, OrgID, DOB, Address 
							FROM Tmp_Passport 
							WHERE EmpID = P_EmpID AND PassportStatusType = 'O';
						END;
						ELSE 
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE Passport P
							SET 
							PPNo 			= TPO.PPNo,	 
							RawData 		= TPO.RawData,	
							PName 		= TPO.PName,
							IssueDate		= TPO.IssueDate,	
							ExpiryDate	= TPO.ExpiryDate,
                            ImagePath		= TPO.ImagePath,
							UpdatedBy   	= P_LoginId,
							OrgID			= P_OrgID,
							Updated		= NOW(),
                            P.DOB           = TPO.DOB,
                            P.Address       = TPO.Address
							FROM Tmp_Passport TPO WHERE P.EmpID = TPO.EmpID AND TPO.PassportStatusType = 'O'
							AND P.EmpID = P_EmpID AND P.PassportStatusType = 'O';
						END;
						END IF;
					END;
					END IF;
					
                    
					SELECT ImagePath, PPNo INTO V_NEW_PASSPORT_PATH, V_NEW_PPNo 
                    FROM Passport 
					WHERE EmpID = P_EmpID AND PassportStatusType = 'N' 
					AND ImagePath NOT IN (SELECT ImagePath FROM Tmp_Passport WHERE EmpID = P_EmpID AND PassportStatusType = 'N');

					IF EXISTS(SELECT 'X' FROM Tmp_Passport WHERE EmpID = P_EmpID AND PassportStatusType = 'N' LIMIT 1) THEN
					BEGIN 
						IF NOT EXISTS(SELECT 'X' FROM Passport WHERE EmpID = P_EmpID AND PassportStatusType = 'N' LIMIT 1) THEN
						BEGIN
							INSERT INTO Passport(EmpID, RawData, PName, PPNo, IssueDate, ExpiryDate, ImagePath, PassportStatusType, CreatedBy, OrgID, DOB, Address )
							SELECT EmpID, RawData, PName, PPNo, IssueDate, ExpiryDate, ImagePath, PassportStatusType, CreatedBy, OrgID, DOB, Address 
							FROM Tmp_Passport 
							WHERE EmpID = P_EmpID AND PassportStatusType = 'N';
						END;
						ELSE
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE Passport P
							SET 
							PPNo 				= TPN.PPNo,	 
							RawData 			= TPN.RawData,	
							PName 			= TPN.PName,
							IssueDate			= TPN.IssueDate,	
							ExpiryDate		= TPN.ExpiryDate,
                            ImagePath			= TPN.ImagePath,
							UpdatedBy   		= P_LoginId,
							OrgID				= P_OrgID,
							Updated			= NOW(),
							P.DOB           	= TPN.DOB,
                            P.Address       	= TPN.Address
							FROM Tmp_Passport TPN WHERE P.EmpID = TPN.EmpID AND TPN.PassportStatusType = 'N'
							AND P.EmpID = P_EmpID  AND P.PassportStatusType = 'N';
						END;
						END IF;
					END;
					END IF;
				
                     
					SELECT ImagePath, VisaId INTO  V_VISA_PATH, V_VisaId 
                    FROM Visa 
					WHERE EmpID = P_EmpID AND ImagePath NOT IN (SELECT ImagePath FROM Tmp_Visa WHERE EmpID = P_EmpID);

					IF EXISTS(SELECT 'X' FROM Tmp_Visa WHERE EmpID = P_EmpID LIMIT 1) THEN
					BEGIN 
						IF NOT EXISTS(SELECT 'X' FROM Visa WHERE EmpID = P_EmpID LIMIT 1) THEN
						BEGIN   
							INSERT INTO Visa(EmpID, VName, RawData, VisaID, IssueDate, ExpiryDate, ImagePath, CreatedBy, OrgID, UID, Sponsor, DOB, Profession)
							SELECT EmpID, VName, RawData, VisaID, IssueDate, ExpiryDate, ImagePath, CreatedBy, OrgID, UID, Sponsor, DOB, Profession
							FROM Tmp_Visa 
							WHERE EmpID = P_EmpID; 
						END;
						ELSE
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE Visa V
							SET 
							VName 		= TV.VName,	
							RawData 		= TV.RawData, 	
							VisaID		= TV.VisaID,	
							IssueDate		= TV.IssueDate,
							ExpiryDate	= TV.ExpiryDate,
                            ImagePath		= TV.ImagePath,
							UpdatedBy     = P_LoginId,
							OrgID			= P_OrgID,
							Updated		= NOW(3),
                            V.UID           = TV.UID,
                            V.Sponsor       = TV.Sponsor,
                            V.DOB			= TV.DOB,
                            V.Profession	= TV.Profession
							FROM Tmp_Visa TV WHERE V.EmpID = TV.EmpID
							AND V.EmpID = P_EmpID;
						END;
						END IF;
					END;
					END IF;
					
                    
					SELECT ImagePath, DLNo INTO  V_DRIVING_LICENSE_PATH, V_DLNo 
                    FROM DrivingLicense 
					WHERE EmpID = P_EmpID AND ImagePath NOT IN (SELECT ImagePath FROM Tmp_DrivingLicense WHERE EmpID = P_EmpID);
                    
					IF EXISTS(SELECT 'X' FROM Tmp_DrivingLicense WHERE EmpID = P_EmpID LIMIT 1) THEN
					BEGIN
						IF NOT EXISTS(SELECT 'X' FROM DrivingLicense WHERE EmpID = P_EmpID LIMIT 1) THEN
						BEGIN
							INSERT INTO DrivingLicense(EmpID, DName, RawData, DLNo, IssueDate, ExpiryDate, ImagePath, CreatedBy, OrgID, DOB)
							SELECT EmpID, DName, RawData, DLNo, IssueDate, ExpiryDate, ImagePath, CreatedBy, OrgID, DOB
							FROM Tmp_DrivingLicense 
							WHERE EmpID = P_EmpID;
						END;
						ELSE
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE DrivingLicense D
							SET 
							DName 		= TD.DName,
							RawData 		= TD.RawData,
							DLNo			= TD.DLNo,
							IssueDate		= TD.IssueDate,
							ExpiryDate	= TD.ExpiryDate,
                            ImagePath		= TD.ImagePath,
							UpdatedBy     = P_LoginId,
							OrgID			= P_OrgID,
                            DOB			= TD.DOB,
							Updated		= NOW()
							FROM Tmp_DrivingLicense TD WHERE D.EmpID = TD.EmpID
							AND D.EmpID = P_EmpID;
						END;
						END IF;
					END;
					END IF;
					
                    
					SELECT ImagePath, EMID INTO  V_IMAGE_PATH, V_EMID 
                    FROM Emirates 
					WHERE EmpID = P_EmpID AND ImagePath NOT IN (SELECT ImagePath FROM Tmp_Emirates WHERE EmpID = P_EmpID);

					IF EXISTS(SELECT 'X' FROM Tmp_Emirates WHERE EmpID = P_EmpID LIMIT 1) THEN
					BEGIN 
						IF NOT EXISTS(SELECT 'X' FROM Emirates WHERE EmpID = P_EmpID LIMIT 1) THEN
						BEGIN   
							INSERT INTO Emirates(EmpID, EMName, RawData, EMID, IssueDate, ExpiryDate, ImagePath, CreatedBy, OrgID, DOB)
							SELECT EmpID, EMName, RawData, EMID, IssueDate, ExpiryDate, ImagePath, CreatedBy, OrgID, DOB
							FROM Tmp_Emirates 
							WHERE EmpID = P_EmpID; 
						END;
						ELSE
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE Emirates EM
							SET 
							EMName 		= TE.EMName,	
							RawData 		= TE.RawData, 	
							EMID			= TE.EMID,	
							IssueDate	= TE.IssueDate,
							ExpiryDate	= TE.ExpiryDate,
                            ImagePath	= TE.ImagePath,
							UpdatedBy    = P_LoginId,
							OrgID		= P_OrgID,
                            DOB			= TE.DOB,
							Updated		= NOW()
							FROM Tmp_Emirates TE WHERE EM.EmpID = TE.EmpID
							AND EM.EmpID = P_EmpID;
						END;
						END IF;
					END;
					END IF;                    
					
					IF EXISTS(SELECT 'X' FROM Tmp_AdditionalDocuments WHERE EmpID = P_EmpID LIMIT 1) THEN
					BEGIN
                        IF EXISTS(SELECT 'X' FROM Tmp_AdditionalDocuments  WHERE EmpID = P_EmpID AND AD_UUID
										IN (SELECT AD_UUID FROM AdditionalDocuments WHERE EmpID = P_EmpID)) THEN
                        BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE AdditionalDocuments A
                            SET 
                            EmpID		= TA.EmpID,
                            DocType	= TA.DocType,
                            DocPath   = TA.DocPath,
                            UpdatedBy	= TA.UpdatedBy,
                            OrgID		= TA.OrgID
                            FROM Tmp_AdditionalDocuments TA WHERE TA.EmpID = A.EmpID 
                            AND A.AD_UUID = TA.AD_UUID
                            AND A.EmpID = P_EmpID;
						END;
                        END IF;
                        
						IF EXISTS(SELECT 'X' FROM Tmp_AdditionalDocuments  WHERE EmpID = P_EmpID AND AD_UUID
										NOT IN (SELECT AD_UUID FROM AdditionalDocuments WHERE EmpID = P_EmpID)) THEN 
                        BEGIN		
                            INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID)
                            SELECT AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID FROM Tmp_AdditionalDocuments 
                            WHERE EmpID = P_EmpID AND AD_UUID NOT IN (SELECT AD_UUID FROM AdditionalDocuments WHERE EmpID = P_EmpID);
                        END;
                        END IF;

                    END;
					END IF;
                    
--					SQL_SAFE_UPDATES := 0;
					UPDATE Employee
					SET StepStatus = 6
					WHERE EmpID = P_EmpID AND RowStatus = 'A';
                    
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
                    
                    
					
                    
                    
                    OPEN cur2 FOR SELECT EmpID, AD_UUID, UPPER(DocType) AS DocType, DocPath 
					FROM AdditionalDocuments WHERE EmpID = P_EmpID 
					AND AD_UUID NOT IN (SELECT AD_UUID FROM Tmp_AdditionalDocuments WHERE EmpID = P_EmpID)
                    UNION
                    SELECT P_EmpID AS EmpID, V_OLD_PPNo AS Old_PPNo, V_OLD_PASSPORT_TYPE AS DocType, V_OLD_PASSPORT_PATH AS DocPath
                    UNION
                    SELECT P_EmpID AS EmpID, V_NEW_PPNo AS New_PPNo, V_NEW_PASSPORT_TYPE AS DocType, V_NEW_PASSPORT_PATH AS DocPath
                    UNION
                    SELECT P_EmpID AS EmpID, V_VisaId AS VisaId, V_VISA_TYPE AS DocType, V_VISA_PATH AS DocPath
                    UNION
                    SELECT P_EmpID AS EmpID, V_DLNo AS DLNo, V_DRIVING_LICENSE_TYPE AS DocType, V_DRIVING_LICENSE_PATH AS DocPath
					UNION
                    SELECT P_EmpID AS EmpID, V_EMID AS EMID, V_EMIRATESID_TYPE AS DocType, V_IMAGE_PATH AS DocPath;
                    
--                    SQL_SAFE_UPDATES := 0;
                    DELETE FROM AdditionalDocuments 
					WHERE EmpID = P_EmpID AND AD_UUID NOT IN (SELECT AD_UUID FROM Tmp_AdditionalDocuments WHERE EmpID = P_EmpID);
                END;
                ELSE
                BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 34;
                END;
				END IF;
				COMMIT;
				END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Employee_Complete_Detail_V2', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employee_details_docs(IN input_json json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID					BIGINT;
 	V_Emp_UUID 				VARCHAR(50);
    V_OrgCode				VARCHAR(50);
 	V_EmpID 				VARCHAR(50);
 	V_EmailID 				VARCHAR(50);
 	V_ES_UUID 				VARCHAR(50);
 	V_StatusCode 			VARCHAR(50);
 	V_StatusSubCode 		VARCHAR(50);
 	V_StartDate 			VARCHAR(50);
 	V_EndDate 				VARCHAR(50);
 	V_SubCodeReason 		VARCHAR(300);
 	V_StatusRemarks 		VARCHAR(300);
    V_PrimaryClient_UUID	VARCHAR(50);
    V_ESH_ID				INT;
 	V_EC_UUID 				VARCHAR(50);
    V_StatusFlag 			SMALLINT DEFAULT 0;
    V_Flag 					SMALLINT DEFAULT 0;
    V_ClientFlag 			SMALLINT DEFAULT 0;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN



	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT PrimaryClient_UUID INTO V_PrimaryClient_UUID FROM ClientDetail WHERE Client_UUID = P_SubClientID AND OrgID = P_OrgID;
				
                IF (COALESCE(P_SubClientID, '') <> '') THEN
                BEGIN
					IF (COALESCE(P_ProcessHeadID, '') <> '') THEN
					BEGIN
						IF EXISTS(SELECT 'X' FROM ProcessHead WHERE OrgID = P_OrgID AND Client_UUID = P_SubClientID
															AND ProcessHead_UUID = COALESCE(P_ProcessHeadID, '') LIMIT 1) THEN
						BEGIN
							IF COALESCE(P_FleetCoordinatorID, '') <> '' 
								AND NOT EXISTS (SELECT 'X' FROM FleetCoordinatorDetails WHERE OrgID = P_OrgID
										AND ProcessHead_UUID = P_ProcessHeadID AND FC_UUID = P_FleetCoordinatorID LIMIT 1) THEN
									
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 101;
							END;
							ELSE 
							BEGIN
								V_ClientFlag := 1;
							END;
							END IF;
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
						END;
						END IF;
					END;
					ELSE 
					BEGIN
						V_ClientFlag := 1; 
					END;
					END IF;
				END;
				ELSE 
				BEGIN	
					V_ClientFlag := 1;
				END;
				END IF;
					
				IF (V_ClientFlag = 1) THEN
				BEGIN 
						IF EXISTS(SELECT 'X' FROM Employee WHERE SessionID = P_SessionID AND EmpID <> COALESCE(P_EmpID, '') 
																			AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN
							IF EXISTS(SELECT 'X' FROM Employee WHERE SessionID = P_SessionID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 47;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'SessionID already assigned to another Employee' AS msg;									
							END;
							END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM Employee WHERE EmailID = P_EmailID AND EmpID <> COALESCE(P_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Employee WHERE EmailID = P_EmailID AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 17;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This EmailID already assigned to another Employee' AS msg;									
							END;
							END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM Employee WHERE EmpID <> COALESCE(P_EmpID, '')
											AND EmpClientID = P_EmpClientID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 84;
						END;
                        ELSE IF EXISTS(SELECT 'X' FROM Passport WHERE PPNo = P_New_Passport_ID
										AND P_Upload_New_Passport = 1 AND EmpID <> COALESCE(P_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Passport WHERE PPNo = P_New_Passport_ID
														AND P_Upload_New_Passport = 1 AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'New Passport already exists' AS msg;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This New Passport already assigned to another Employee' AS msg;									
							END;
							END IF;
						END;
                        ELSE IF EXISTS(SELECT 'X' FROM Passport WHERE PPNo = P_Old_Passport_ID
										AND P_Upload_Old_Passport = 1 AND EmpID <> COALESCE(P_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Passport WHERE PPNo = P_Old_Passport_ID
														AND P_Upload_Old_Passport = 1 AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'Old Passport already exists' AS msg;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This Old Passport already assigned to another Employee' AS msg;									
							END;
							END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM Visa WHERE VisaID = P_Visa_ID AND P_Upload_Visa = 1 AND EmpID <> COALESCE(P_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Visa WHERE VisaID = P_Visa_ID AND P_Upload_Visa = 1 AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT 400 AS sts, 'Visa already exists' AS msg;
							END; 
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'Visa already assigned to another Employee' AS msg;									
							END;
						  END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM Emirates WHERE EMID = P_Emirates_ID 
												AND P_Upload_EmiratesID = 1 AND EmpID <> COALESCE(P_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Emirates WHERE EMID = P_Emirates_ID AND P_Upload_EmiratesID = 1 AND RowStatus = 'A'  LIMIT 1) THEN
							BEGIN
								SELECT 400 AS sts, 'EmiratesID already exists' AS msg;									
							END; 
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'EmiratesID already assigned to another Employee' AS msg;									
							END;
							 END IF;
						END; 
						ELSE IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_DrivingLicense_ID 
												AND P_Upload_DrivingLicense = 1 AND EmpID <> COALESCE(P_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN
							IF NOT EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_DrivingLicense_ID AND P_Upload_DrivingLicense = 1 AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT 400 AS sts, 'Driving License already exists' AS msg;									
							END; 
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'Driving License already assigned to another Employee' AS msg;									
							END;
							END IF;
						END; 
						ELSE IF EXISTS(SELECT 'X' FROM Insurance WHERE InsuranceNo = P_InsuranceNo AND P_Upload_Insurance = 1 
																AND EmpID <> COALESCE(P_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Insurance WHERE InsuranceNo = P_InsuranceNo AND P_Upload_Insurance = 1 AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT 400 AS sts, 'Insurance already exists' AS msg;
							END; 
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'Insurance already assigned to another Employee' AS msg;									
							END;
						  END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM Employee WHERE Personal_ContactNo = P_Personal_Contact_Number 
									AND EmpID <> COALESCE(P_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN
							IF EXISTS(SELECT 'X' FROM Employee WHERE Personal_ContactNo = P_Personal_Contact_Number AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 105;
							END;
							ELSE 
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 105;
							END;
							END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM Employee WHERE Emergency_ContactNo = P_Emergency_Contact_Number 
									AND EmpID <> COALESCE(P_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN
							IF EXISTS(SELECT 'X' FROM Employee WHERE Emergency_ContactNo = P_Emergency_Contact_Number AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 106;
							END;
							ELSE 
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 106;							
							END;
							END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM Employee WHERE Office_ContactNo = P_Office_ContactNo 
									AND EmpID <> COALESCE(P_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN
							IF EXISTS(SELECT 'X' FROM Employee WHERE Office_ContactNo = P_Office_ContactNo AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 107;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 107;								
							END;
							END IF;
						END;
					
						ELSE
						BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;

							IF (LOWER(P_Savemode) = 'create') THEN
							BEGIN
								IF(COALESCE(P_SessionID, '') <> '') THEN
								BEGIN
									V_Emp_UUID := UPPER(REPLACE(UUID(), '-', ''));
										
									SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;
									
									SELECT EmpID INTO V_EmpID FROM Employee WHERE OrgID = P_OrgID ORDER BY E_ID DESC LIMIT 1;

									IF (COALESCE(V_EmpID, '') = '') THEN
									BEGIN
										V_EmpID := CONCAT(V_OrgCode,'0000');
									END;
									END IF;
								
									V_EmpID := CASE 	WHEN CAST(SUBSTR(V_EmpID, -4) AS INT) < 9 THEN CONCAT(V_OrgCode,'000', SUBSTR(V_EmpID, -4)+1)
														WHEN CAST(SUBSTR(V_EmpID, -4) AS INT) < 99 THEN CONCAT(V_OrgCode,'00', SUBSTR(V_EmpID, -4)+1)
														WHEN CAST(SUBSTR(V_EmpID, -4) AS INT) < 999 THEN CONCAT(V_OrgCode,'0', SUBSTR(V_EmpID, -4)+1)
														WHEN CAST(SUBSTR(V_EmpID, -4) AS INT) < 9999 THEN CONCAT(V_OrgCode, SUBSTR(V_EmpID, -4)+1)  
												  END;

									INSERT INTO Employee(Emp_UUID, EmpID, EName, EmailID, DOB, Nationality, 
									Personal_CountryCode, Personal_ContactNo, Emergency_CountryCode,
									Emergency_ContactNo, Emergency_ContactName, Emergency_ContactRelation, 
									Emergency_CntOtherRelation, CurrentAddress, PermanentAddress, Designation, Department, Office_CountryCode, 
									Office_ContactNo, Emp_Master_RefID, Sponsor, Agency_SPOC, WorkLocation, PassportCustody, 
									PPCustodyReason, StatusCode, StatusSubCode, LastWorkingDate, 
                                    PrimaryClient_UUID, Client_UUID, EmpClientID, ProcessHeadID, FleetCoordinatorID, 
                                    ProjectLiveDate, MOHREStatus, GDFRAStatus, GDFRAStartDate, GDFRAEndDate, CreatedBy, OrgID, SessionID)
									VALUES 
									(V_Emp_UUID, V_EmpID, P_EName, P_EmailID, P_DOB, P_Nationality, 
									P_Personal_Contact_CountryCode, P_Personal_Contact_Number, P_Emergency_Contact_CountryCode, 
									P_Emergency_Contact_Number, P_Emergency_Contact_Name, P_Emergency_Contact_Relation, 
									P_Emergency_Contact_Other_Relation, P_Current_Address, P_Permanent_Address, P_Designation, P_Department, P_Office_CountryCode, 
									P_Office_ContactNo, P_Emp_Master_RefID, P_Sponsor, P_Agency_SPOC, P_Work_Location, P_PassportCustody, 
									P_Passport_Custody_Reason, CASE WHEN P_SubClientID IS NOT NULL THEN 'LIVE' ELSE 'PIPELINE' END, 
                                    CASE WHEN P_SubClientID IS NOT NULL THEN NULL ELSE 'No Client' END, P_LastWorkingDate, 
                                    V_PrimaryClient_UUID, P_SubClientID, P_EmpClientID, P_ProcessHeadID, P_FleetCoordinatorID, 
                                    P_Project_Live_Date, P_MOHRE_Status, P_GDRFA_Status, P_GDRFA_StartDate , P_GDRFA_EndDate ,
                                    P_LoginID, P_OrgID, P_SessionID);
									
									IF(COALESCE(P_SubClientID, '') <> '') THEN
                                    BEGIN
--										SQL_SAFE_UPDATES := 0;
										UPDATE Employee
                                        SET FirstWorkingDate = CURRENT_DATE
                                        WHERE EmpID = V_EmpID AND OrgID = P_OrgID;
                                        
										V_EC_UUID := UPPER(REPLACE(UUID(), '-', ''));
												
										INSERT INTO EmployeeClientDetails(EC_UUID, EmpID, PrimaryClient_UUID, Client_UUID, EmpClientID, AssignDate, OrgID, CreatedBy)
										VALUES
										(V_EC_UUID, V_EmpID, V_PrimaryClient_UUID, P_SubClientID, P_EmpClientID, P_Project_Live_Date, P_OrgID, P_LoginID);
									
										V_ES_UUID := UPPER(REPLACE(UUID(), '-', ''));
									
										INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, 
										StartDate, EndDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
										VALUES
										(V_ES_UUID, V_EmpID, 'LIVE', NULL, CURRENT_DATE, NULL, NULL, NULL, P_OrgID, P_LoginID);
									END;
                                    ELSE
                                    BEGIN
										V_ES_UUID := UPPER(REPLACE(UUID(), '-', ''));

										INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, 
										StartDate, EndDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
										VALUES
										(V_ES_UUID, V_EmpID, 'PIPELINE', 'No Client', CURRENT_DATE, NULL, NULL, NULL, P_OrgID, P_LoginID);
									END;
                                    END IF;
                                    
									V_Flag := 1;
								END;  
								ELSE  
								BEGIN  
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 48;
								END;  
								END IF;
							END;  
									
							ELSE IF (LOWER(P_Savemode) = 'modify') THEN
							BEGIN
								IF EXISTS(SELECT 'X' FROM Employee WHERE EmpID = P_EmpID AND IsArchived = 0 LIMIT 1) THEN
								BEGIN
									SELECT EmailID INTO V_EmailID FROM Employee WHERE EmpID = P_EmpID; 
									
--									SQL_SAFE_UPDATES := 0;
									UPDATE Employee
									SET	
									EName 						= P_EName, 		
									EmailID						= P_EmailID,
									Nationality					= P_Nationality,
									Personal_CountryCode 		= P_Personal_Contact_CountryCode,
									Personal_ContactNo 			= P_Personal_Contact_Number,
									Emergency_CountryCode 		= P_Emergency_Contact_CountryCode,
									Emergency_ContactNo 		= P_Emergency_Contact_Number,
									Emergency_ContactName 		= P_Emergency_Contact_Name,
									Emergency_ContactRelation 	= P_Emergency_Contact_Relation,
                                    Emergency_CntOtherRelation	= P_Emergency_Contact_Other_Relation,
									CurrentAddress 				= P_Current_Address,
									PermanentAddress 			= P_Permanent_Address,
									Designation     			= P_Designation,
									Department					= P_Department,
									Office_CountryCode	 		= P_Office_CountryCode,
									Office_ContactNo			= P_Office_contactno,
									Emp_Master_RefID 			= P_Emp_Master_RefID,
									Sponsor						= P_Sponsor,
									Agency_SPOC					= P_Agency_SPOC,
									WorkLocation				= P_Work_Location,
									PassportCustody				= P_PassportCustody,
									PPCustodyReason				= P_Passport_Custody_Reason,
									LastWorkingDate				= P_LastWorkingDate,
									ProcessHeadID				= P_ProcessHeadID, 
									FleetCoordinatorID			= P_FleetCoordinatorID,
									MOHREStatus					= P_MOHRE_Status, 
									GDFRAStatus					= P_GDRFA_Status,
                                    GDFRAStartDate				= P_GDRFA_StartDate , 
                                    GDFRAEndDate				= P_GDRFA_EndDate ,
									UpdatedBy       			= P_LoginID,
									Updated						= NOW(3)
									WHERE EmpID	= P_EmpID AND OrgID = P_OrgID;
								
								V_Flag := 1;
								END;
								ELSE
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 34;
								END;
								END IF;
							END;
							ELSE
							BEGIN
								SELECT sts, 'InvalID Savemode' AS msg FROM StatusMessage as s WHERE sm_ID = 26;
							END;
							END IF;
							END IF;	
						
						
							IF(V_Flag = 1) THEN
							BEGIN
								V_EmpID := COALESCE(P_EmpID, V_EmpID);
								
								IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserName = V_EmailID AND RowStatus = 'A' LIMIT 1) THEN
								BEGIN
									UPDATE UserDetail
									SET	UserName = P_EmailID
									WHERE UserName = V_EmailID;
								END;
								END IF;
								
								IF(P_Upload_New_Passport = 1) THEN
								BEGIN                            
									IF NOT EXISTS(SELECT 'X' FROM Passport WHERE SessionID = P_SessionID AND PassportStatusType = 'N' AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										INSERT INTO Passport(EmpID, PPNo, PName, RawData, IssueDate, 
										ExpiryDate, PassportStatusType, DOB, Address, Created, CreatedBy, OrgID, SessionID, ImagePath)
										VALUES
										(V_EmpID, P_New_Passport_ID, P_Passport_New_Name, P_Passport_New_RawData, P_Passport_New_IssueDate, 
										P_Passport_New_ExpiryDate, 'N', P_Passport_New_DOB, P_Passport_New_Address, 
										NOW(3), P_LoginID, P_OrgID, P_SessionID, P_Passport_New_ImagePath);
									END;
									ELSE IF EXISTS(SELECT 'X' FROM Passport WHERE SessionID = P_SessionID AND PassportStatusType = 'N' AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										UPDATE Passport
										SET 
										EmpID		= V_EmpID,
										PPNo 		= P_New_Passport_ID,
										RawData 	= P_Passport_New_RawData,
										PName 		= P_Passport_New_Name,
										IssueDate	= P_Passport_New_IssueDate,
										ExpiryDate	= P_Passport_New_ExpiryDate,
										DOB         = P_Passport_New_DOB,
										Address     = P_Passport_New_Address,
										UpdatedBy   = P_LoginID,
										OrgID		= P_OrgID,
										Updated		= NOW(3),
										ImagePath   = P_Passport_New_ImagePath
										WHERE SessionID = P_SessionID AND PassportStatusType = 'N';
									END;
									END IF;
									END IF;
								END;
								ELSE 	
								BEGIN
									DELETE FROM Passport WHERE EmpID = V_EmpID AND PassportStatusType = 'N';
								END;
								END IF;
								
								IF(P_Upload_Old_Passport = 1) THEN
								BEGIN
									IF NOT EXISTS(SELECT 'X' FROM Passport WHERE SessionID = P_SessionID AND PassportStatusType = 'O' AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										INSERT INTO Passport(EmpID, PPNo, PName, RawData, IssueDate, 
										ExpiryDate, PassportStatusType, Address, Created, CreatedBy, OrgID, SessionID, ImagePath)
										VALUES
										(V_EmpID, P_Old_Passport_ID, P_Passport_Old_Name, P_Passport_Old_RawData, P_Passport_Old_IssueDate, 
										P_Passport_Old_ExpiryDate, 'O', P_Passport_Old_Address, NOW(3), P_LoginID, P_OrgID, P_SessionID, P_Passport_Old_ImagePath);
									END;
									ELSE IF EXISTS(SELECT 'X' FROM Passport WHERE SessionID = P_SessionID AND PassportStatusType = 'O' AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										UPDATE Passport
										SET 
										EmpID		= V_EmpID,
										PPNo 		= P_Old_Passport_ID,
										PName 		= P_Passport_Old_Name,
										RawData 	= P_Passport_Old_RawData,
										IssueDate	= P_Passport_Old_IssueDate,
										ExpiryDate	= P_Passport_Old_ExpiryDate,
										Address     = P_Passport_Old_Address,
										UpdatedBy   = P_LoginID,
										OrgID		= P_OrgID,
										Updated		= NOW(3),
										ImagePath   = P_Passport_Old_ImagePath
										WHERE SessionID = P_SessionID AND PassportStatusType = 'O';
									END;
									END IF;
									END IF;
								END;
								ELSE
								BEGIN
									DELETE FROM Passport WHERE EmpID = V_EmpID AND PassportStatusType = 'O';
								END;
								END IF;
								
								IF((P_Upload_New_Passport OR P_Upload_Old_Passport) = 1) THEN
								BEGIN
									DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_PASSPORT';
			
--									INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
--									SELECT UPPER(REPLACE(UUID(), '-', '')) AS AD_UUID, V_EmpID, 'ADD_PASSPORT', jt1.DocPath, P_LoginID, P_OrgID, P_SessionID 
--									FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS DocPathFROM (SELECT JSONB_PATH_QUERY(P_Passport_AdditionDocs::JSONB, "$[*]") json_data) t) jt1;
									
									INSERT INTO AdditionalDocuments
									(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
									SELECT 
									    upper(replace(gen_random_uuid()::text,'-','')) AS AD_UUID,
									    V_EmpID,
									    'ADD_PASSPORT',
									    jsonb_array_elements_text(P_Passport_AdditionDocs::jsonb) AS DocPath,
									    P_LoginID,
									    P_OrgID,
									    P_SessionID;
									
								END;
								ELSE
								BEGIN
									DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_PASSPORT';
								END;
								END IF;
							
								IF (P_Upload_Visa = 1) THEN
								BEGIN
									IF NOT EXISTS(SELECT 'X' FROM Visa WHERE SessionID = P_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										INSERT INTO Visa(EmpID, VisaID, VName, RawData, IssueDate, ExpiryDate, 
										PPNo, UID, Sponsor, Profession, VisaStatus, VisaStatusPath, 
                                        VisaStatusDate, DOB, Created, CreatedBy, OrgID, SessionID, ImagePath)
										VALUES
										(V_EmpID, P_Visa_ID, P_Visa_Name, P_Visa_RawData, P_Visa_IssueDate, P_Visa_ExpiryDate, 
										P_Visa_Passport_ID, P_Visa_UID, P_Visa_Sponsor, P_Visa_Profession, P_Visa_Status, P_VisaStatusPath, 
                                        P_Visa_Status_Date, P_Visa_DOB, NOW(3), P_LoginID, P_OrgID, P_SessionID, P_Visa_ImagePath);
									END;
									ELSE IF EXISTS(SELECT 'X' FROM Visa WHERE SessionID = P_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										UPDATE Visa
										SET 
										EmpID			= V_EmpID,
										VisaID 			= P_Visa_ID,
										VName 			= P_Visa_Name,
										RawData 		= P_Visa_RawData,
										IssueDate		= P_Visa_IssueDate,
										ExpiryDate		= P_Visa_ExpiryDate,
										UID             = P_Visa_UID,
										Sponsor         = P_Visa_Sponsor,
										DOB				= P_Visa_DOB,
										PPNo			= P_Visa_Passport_ID,
										Profession		= P_Visa_Profession,
                                        VisaStatus		= P_Visa_Status, 
                                        VisaStatusPath	= P_VisaStatusPath,
                                        VisaStatusDate	= P_Visa_Status_Date,
										UpdatedBy       = P_LoginID,
										OrgID			= P_OrgID,
										Updated			= NOW(3),
										ImagePath   	= P_Visa_ImagePath
										WHERE SessionID = P_SessionID;
									END;
									END IF;
									END IF;
									
									IF(COALESCE(P_Visa_AdditionDocs, '') <> '') THEN
									BEGIN	
										DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_VISA';
										
--										INSERT INTO AdditionalDocuments (AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
--										SELECT UPPER(REPLACE(UUID(), '-', '')) AS AD_UUID, V_EmpID, 'ADD_VISA', jt1.DocPath, P_LoginID, P_OrgID, P_SessionID 
--										FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS DocPathFROM (SELECT JSONB_PATH_QUERY(P_Visa_AdditionDocs::JSONB, "$[*]") json_data) t) jt1;
										
										INSERT INTO AdditionalDocuments 
										(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
										SELECT 
										    upper(replace(gen_random_uuid()::text,'-','')) AS AD_UUID,
										    V_EmpID,
										    'ADD_VISA',
										    jsonb_array_elements_text(P_Visa_AdditionDocs::jsonb) AS DocPath,
										    P_LoginID,
										    P_OrgID,
										    P_SessionID;									
									END;
									ELSE
									BEGIN
										DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_VISA';
									END;
									END IF;
								END;
								ELSE
								BEGIN
									DELETE FROM Visa WHERE EmpID = V_EmpID;
									DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_VISA';
								END;
								END IF;
								
								IF(P_Upload_EmiratesID = 1) THEN
								BEGIN
									IF NOT EXISTS(SELECT 'X' FROM Emirates WHERE SessionID = P_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										INSERT INTO Emirates(EmpID, EMID, EMName, RawData, IssueDate, 
										ExpiryDate, DOB, Created, CreatedBy, OrgID, SessionID, ImagePath)
										VALUES
										(V_EmpID, P_Emirates_ID, P_EmiratesID_Name, P_EmiratesID_RawData, P_EmiratesID_IssueDate, 
										P_EmiratesID_ExpiryDate, P_EmiratesID_DOB, NOW(3), P_LoginID, P_OrgID, P_SessionID, P_EmiratesID_ImagePath);
									END;                        
									ELSE IF EXISTS(SELECT 'X' FROM Emirates WHERE SessionID = P_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										UPDATE Emirates
										SET 
										EmpID			= V_EmpID,
										EMID			= P_Emirates_ID,
										EMName 			= P_EmiratesID_Name,
										RawData 		= P_EmiratesID_RawData,
										IssueDate		= P_EmiratesID_IssueDate,
										ExpiryDate		= P_EmiratesID_ExpiryDate,
										DOB				= P_EmiratesID_DOB,
										UpdatedBy       = P_LoginID,
										OrgID			= P_OrgID,
										Updated			= NOW(3),
										ImagePath		= P_EmiratesID_ImagePath
										WHERE SessionID = P_SessionID;
									END;
									END IF;
									END IF;
									
									IF(COALESCE(P_EmiratesID_AdditionDocs, '') <> '') THEN
									BEGIN
										DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_EMIRATESID';
										
--										INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
--										SELECT UPPER(REPLACE(UUID(), '-', '')) AS AD_UUID, V_EmpID, 'ADD_EMIRATESID', jt1.DocPath, P_LoginID, P_OrgID, P_SessionID 
--										FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS DocPathFROM (SELECT JSONB_PATH_QUERY(P_EmiratesID_AdditionDocs::JSONB, "$[*]") json_data) t) jt1;
									
										INSERT INTO AdditionalDocuments
										(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
										SELECT 
										    upper(replace(gen_random_uuid()::text,'-','')) AS AD_UUID,
										    V_EmpID,
										    'ADD_EMIRATESID',
										    jsonb_array_elements_text(P_EmiratesID_AdditionDocs::jsonb) AS DocPath,
										    P_LoginID,
										    P_OrgID,
										    P_SessionID;
									END;
									ELSE
									BEGIN
										DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_EMIRATESID';
									END;
									END IF;
								END; 
								ELSE
								BEGIN
									DELETE FROM Emirates WHERE EmpID = V_EmpID;
									DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_EMIRATESID';
								END;
								END IF;
								
								IF(P_Upload_DrivingLicense = 1) THEN
								BEGIN
									IF NOT EXISTS(SELECT 'X' FROM DrivingLicense WHERE SessionID = P_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										INSERT INTO DrivingLicense(EmpID, DLNo, DName, RawData, IssueDate, 
										ExpiryDate, DOB, Created, CreatedBy, OrgID, SessionID, ImagePath)
										VALUES
										(V_EmpID, P_DrivingLicense_ID, P_DrivingLicense_Name, P_DrivingLicense_RawData, P_DrivingLicense_IssueDate, 
										P_DrivingLicense_ExpiryDate, P_DrivingLicense_DOB, NOW(3), P_LoginID, P_OrgID, P_SessionID, P_DrivingLicense_ImagePath);
									END;
									ELSE IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE SessionID = P_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										UPDATE DrivingLicense
										SET 
										EmpID				= V_EmpID,
										DLNo				= P_DrivingLicense_ID,
										DName 				= P_DrivingLicense_Name,
										RawData 			= P_DrivingLicense_RawData,
										IssueDate			= P_DrivingLicense_IssueDate,
										ExpiryDate			= P_DrivingLicense_ExpiryDate,
										DOB					= P_DrivingLicense_DOB,
										UpdatedBy       	= P_LoginID,
										OrgID				= P_OrgID,
										Updated				= NOW(3), 
										ImagePath			= P_DrivingLicense_ImagePath
										WHERE SessionID = P_SessionID;
									END;
									END IF;
									END IF;
									
									IF(COALESCE(P_DrivingLicense_AdditionDocs, '') <> '') THEN
									BEGIN	
										DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_DRIVING_LICENSE';
										
--										INSERT INTO AdditionalDocuments (AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
--										SELECT UPPER(REPLACE(UUID(), '-', '')) AS AD_UUID, V_EmpID, 'ADD_DRIVING_LICENSE', jt1.DocPath, P_LoginID, P_OrgID, P_SessionID 
--										FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS DocPathFROM (SELECT JSONB_PATH_QUERY(P_DrivingLicense_AdditionDocs::JSONB, "$[*]") json_data) t) jt1;
										INSERT INTO AdditionalDocuments 
										(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
										SELECT 
										    upper(replace(gen_random_uuid()::text,'-','')) AS AD_UUID,
										    V_EmpID,
										    'ADD_DRIVING_LICENSE',
										    jsonb_array_elements_text(P_DrivingLicense_AdditionDocs::jsonb) AS DocPath,
										    P_LoginID,
										    P_OrgID,
										    P_SessionID;
									
									END;
									ELSE
									BEGIN
										DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_DRIVING_LICENSE';
									END;
									END IF;
								END;
								ELSE
								BEGIN
									DELETE FROM DrivingLicense WHERE EmpID = V_EmpID;
									DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_DRIVING_LICENSE';
								END;
								END IF;
							
								IF (P_Upload_Insurance = 1) THEN
								BEGIN
									IF NOT EXISTS(SELECT 'X' FROM Insurance WHERE SessionID = P_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										INSERT INTO Insurance(EmpID, InsuranceNo, IName, RawData, IssueDate, ExpiryDate, 
										DHA_ID, Category, DOB, InsurancePolicy, InsuranceEMID, Created, CreatedBy, OrgID, SessionID, ImagePath)
										VALUES
										(V_EmpID, P_InsuranceNo, P_Insurance_Name, P_Insurance_RawData, P_Insurance_IssueDate, P_Insurance_ExpiryDate, 
										P_Insurance_DHA_ID, P_Insurance_Category, P_Insurance_DOB, P_Insurance_Policy, P_Insurance_Emirates_ID, 
										NOW(3), P_LoginID, P_OrgID, P_SessionID, P_Insurance_ImagePath);
									END;
									ELSE IF EXISTS(SELECT 'X' FROM Insurance WHERE SessionID = P_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										UPDATE Insurance
										SET 
										EmpID					= V_EmpID,
										InsuranceNo				= P_InsuranceNo, 
										IName					= P_Insurance_Name, 
										RawData					= P_Insurance_RawData, 
										IssueDate				= P_Insurance_IssueDate, 
										ExpiryDate				= P_Insurance_ExpiryDate, 
										DHA_ID					= P_Insurance_DHA_ID, 
										Category				= P_Insurance_Category, 
										DOB						= P_Insurance_DOB, 
										InsurancePolicy			= P_Insurance_Policy,
										InsuranceEMID			= P_Insurance_Emirates_ID,
										UpdatedBy       		= P_LoginID,
										OrgID					= P_OrgID,
										Updated					= NOW(3),
										ImagePath				= P_Insurance_ImagePath
										WHERE SessionID = P_SessionID;
									END;
									END IF;
									END IF;
									
									IF(COALESCE(P_Insurance_AdditionDocs, '') <> '') THEN
									BEGIN
										DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_INSURANCE';
										
--										INSERT INTO AdditionalDocuments (AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
--										SELECT UPPER(REPLACE(UUID(), '-', '')) AS AD_UUID, V_EmpID, 'ADD_INSURANCE', jt1.DocPath, P_LoginID, P_OrgID, P_SessionID 
--										FROM LATERAL( SELECT (json_data->>')::VARCHAR(1000) AS DocPathFROM (SELECT JSONB_PATH_QUERY(P_Insurance_AdditionDocs::JSONB, "$[*]") json_data) t) jt1;

										INSERT INTO AdditionalDocuments 
										(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
										SELECT 
										    upper(replace(gen_random_uuid()::text,'-','')) AS AD_UUID,
										    V_EmpID,
										    'ADD_INSURANCE',
										    jsonb_array_elements_text(P_Insurance_AdditionDocs::jsonb) AS DocPath,
										    P_LoginID,
										    P_OrgID,
										    P_SessionID;
									END;
									ELSE
									BEGIN
										DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_INSURANCE';
									END;
									END IF;
								END;
								ELSE
								BEGIN
									DELETE FROM Insurance WHERE EmpID = V_EmpID;
									DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType = 'ADD_INSURANCE';
								END;
								END IF;
								
--								DROP  TABLE IF EXISTS TempDocPaths;
--								CREATE TEMP TABLE TempDocPaths
--								SELECT UPPER(REPLACE(UUID(), '-','')) AS AD_UUID, DocType, DocPath FROM LATERAL
--								( SELECT
--												 (json_data->>')::VARCHAR(50) AS DocType, 
--												 (json_data->>')::VARCHAR(255) AS DocPath
--								FROM (SELECT JSONB_PATH_QUERY(P_OtherDocuments::JSONB, "$[*]") json_data) t)jt;    

								DROP TABLE IF EXISTS TempDocPaths;

								CREATE TEMP TABLE TempDocPaths AS
								SELECT 
								    upper(replace(gen_random_uuid()::text,'-','')) AS AD_UUID,
								    DocType,
								    DocPath
								FROM jsonb_to_recordset(P_OtherDocuments::jsonb) AS jt(
								    DocType VARCHAR(50),
								    DocPath VARCHAR(255)
								);
		
								IF EXISTS(SELECT 'X' FROM TempDocPaths WHERE AD_UUID IS NOT NULL) THEN
								BEGIN
									DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID AND DocType IN (
									SELECT DocType FROM TempDocPaths WHERE DocType NOT IN ('ADD_PASSPORT', 'ADD_VISA', 'ADD_DRIVING_LICENSE', 'ADD_EMIRATESID', 'ADD_INSURANCE'));

									INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
									SELECT AD_UUID, V_EmpID, DocType, DocPath, P_LoginID, P_OrgID, P_SessionID FROM TempDocPaths
									WHERE DocType NOT IN ('ADD_PASSPORT', 'ADD_VISA', 'ADD_DRIVING_LICENSE', 'ADD_EMIRATESID', 'ADD_INSURANCE');
								END;
								ELSE
								BEGIN
									DELETE FROM AdditionalDocuments WHERE SessionID = P_SessionID 
									AND DocType NOT IN ('ADD_PASSPORT', 'ADD_VISA', 'ADD_EMIRATESID', 'ADD_DRIVING_LICENSE', 'ADD_INSURANCE');
								END;
								END IF;
								
								SELECT sts, (CASE WHEN COALESCE(P_EmpID, '') = '' THEN msg ELSE 'Updated Successfully' END) msg, V_EmpID AS empid
								FROM StatusMessage as s WHERE sm_ID = 1;
							END;
							ELSE
							BEGIN
								SELECT sts, ('Invalid Details') msg, V_EmpID AS empid FROM StatusMessage as s WHERE sm_ID = 34;
							END;
							END IF;
								
							COMMIT;
						END;			
						END IF;
						END IF;
						END IF;
						END IF;
						END IF;
						END IF;
						END IF;
						END IF;
						END IF;
						END IF;
						END IF;
						END IF;

				END;
				END IF;
            
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Employee_Details_Docs', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

    
	

					
                                

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employee_details_excel(IN p_loginid character varying, IN p_orgid bigint, IN p_updateemployees json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

    DECLARE 
	V_OrgID BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

    

    
    SELECT OrgId
    INTO V_OrgID
    FROM UserDetail
    WHERE UserID = P_LoginID
    LIMIT 1;

    IF (COALESCE(V_OrgID, -1) <> -1) THEN
    BEGIN
        IF EXISTS (SELECT 1 FROM OrgDetail WHERE OrgId = P_OrgID LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgID) THEN
            BEGIN
            
                

--                DROP TEMPORARY TABLE IF EXISTS TempUpdateEmployees;
--                CREATE TEMPORARY TABLE TempUpdateEmployees AS
--                SELECT *
--                FROM LATERAL(
--                    SELECT
--                                                   (json_data->>')::VARCHAR(50) AS employee_id,
--                           (json_data->>')::VARCHAR(10) AS input_personal_contact_country_code,
--                                 (json_data->>')::VARCHAR(20) AS input_personal_contact_number,
--                               (json_data->>')::VARCHAR(10) AS input_work_contact_country_code,
--                                     (json_data->>')::VARCHAR(20) AS input_work_contact_number,
--                          (json_data->>')::VARCHAR(10) AS input_emergency_contact_country_code,
--                                (json_data->>')::VARCHAR(20) AS input_emergency_contact_number,
--                                  (json_data->>')::VARCHAR(50) AS input_emergency_contact_name,
--                              (json_data->>')::VARCHAR(50) AS input_emergency_contact_relation,
--                        (json_data->>')::VARCHAR(50) AS input_emergency_contact_other_relation,
--                                      (json_data->>')::DATE AS input_first_working_date,
--                                             (json_data->>')::VARCHAR(50) AS input_designation,
--                                             (json_data->>')::VARCHAR(50) AS input_visa_status,
--                                        (json_data->>')::DATE AS input_visa_status_date,
--                                            (json_data->>')::VARCHAR(50) AS input_mohre_status,
--                                            (json_data->>')::VARCHAR(50) AS input_gdrfa_status,
--                                        (json_data->>')::DATE AS input_gdrfa_entry_date,
--                                         (json_data->>')::DATE AS input_gdrfa_exit_date,
--                                        (json_data->>')::VARCHAR(50) AS input_passport_custody,
--                                 (json_data->>')::VARCHAR(100) AS input_passport_custody_reason,
--                                           (json_data->>')::VARCHAR(50) AS input_work_location
--                FROM (SELECT JSONB_PATH_QUERY(P_UpdateEmployees::JSONB, "$[*]") json_data) t) AS jt;


				DROP TABLE IF EXISTS TempUpdateEmployees;

				CREATE TEMP TABLE TempUpdateEmployees AS
				SELECT *
				FROM jsonb_to_recordset(P_UpdateEmployees::jsonb) AS jt(
				    employee_id VARCHAR(50),
				    input_personal_contact_country_code VARCHAR(10),
				    input_personal_contact_number VARCHAR(20),
				    input_work_contact_country_code VARCHAR(10),
				    input_work_contact_number VARCHAR(20),
				    input_emergency_contact_country_code VARCHAR(10),
				    input_emergency_contact_number VARCHAR(20),
				    input_emergency_contact_name VARCHAR(50),
				    input_emergency_contact_relation VARCHAR(50),
				    input_emergency_contact_other_relation VARCHAR(50),
				    input_first_working_date DATE,
				    input_designation VARCHAR(50),
				    input_visa_status VARCHAR(50),
				    input_visa_status_date DATE,
				    input_mohre_status VARCHAR(50),
				    input_gdrfa_status VARCHAR(50),
				    input_gdrfa_entry_date DATE,
				    input_gdrfa_exit_date DATE,
				    input_passport_custody VARCHAR(50),
				    input_passport_custody_reason VARCHAR(100),
				    input_work_location VARCHAR(50)
				);

                DROP  TABLE IF EXISTS TempEmployeeUpdateRemarks;
                CREATE TEMP TABLE TempEmployeeUpdateRemarks (
                    employee_id VARCHAR(50),
                    remarks     VARCHAR(200)
                );

              
                

                INSERT INTO TempEmployeeUpdateRemarks (employee_id, remarks)
                SELECT T.employee_id, 'Invalid EmployeeID'
                FROM TempUpdateEmployees T
                LEFT JOIN Employee E
                    ON E.EmpID = T.employee_id
                   AND E.OrgID = P_OrgID
                   AND E.RowStatus = 'A'
                WHERE E.EmpID IS NULL;


                
     
                
                INSERT INTO TempEmployeeUpdateRemarks (employee_id, remarks)
                SELECT DISTINCT T.employee_id, 'Personal contact number already exists'
                FROM TempUpdateEmployees T
                JOIN Employee E
                    ON  E.Personal_ContactNo = T.input_personal_contact_number
                    AND E.EmpID <> T.employee_id
                    AND E.RowStatus = 'A'
                WHERE T.input_personal_contact_number IS NOT NULL;

                
                INSERT INTO TempEmployeeUpdateRemarks (employee_id, remarks)
                SELECT DISTINCT T.employee_id, 'Emergency contact number already exists'
                FROM TempUpdateEmployees T
                JOIN Employee E
                    ON  E.Emergency_ContactNo = T.input_emergency_contact_number
                    AND E.EmpID <> T.employee_id
                    AND E.RowStatus = 'A'
                WHERE T.input_emergency_contact_number IS NOT NULL;

                
                INSERT INTO TempEmployeeUpdateRemarks (employee_id, remarks)
                SELECT DISTINCT T.employee_id, 'Work contact number already exists'
                FROM TempUpdateEmployees T
                JOIN Employee E
                    ON  E.Office_ContactNo = T.input_work_contact_number
                    AND E.EmpID <> T.employee_id
                    AND E.RowStatus = 'A'
                WHERE T.input_work_contact_number IS NOT NULL;

             
                
                
                
         

                
                DROP  TABLE IF EXISTS TempDupPersonal;
                CREATE TEMP TABLE TempDupPersonal AS
                SELECT
                    input_personal_contact_number AS contact_no,
                    MIN(employee_id)              AS keep_emp_id
                FROM TempUpdateEmployees
                WHERE input_personal_contact_number IS NOT NULL
                GROUP BY input_personal_contact_number
                HAVING COUNT(*) > 1;

                INSERT INTO TempEmployeeUpdateRemarks (employee_id, remarks)
                SELECT DISTINCT T.employee_id,
                       'Personal contact number already exists'
                FROM TempUpdateEmployees T
                JOIN TempDupPersonal D
                      ON D.contact_no = T.input_personal_contact_number
                WHERE T.employee_id <> D.keep_emp_id;

                
                DROP  TABLE IF EXISTS TempDupEmergency;
                CREATE TEMP TABLE TempDupEmergency AS
                SELECT
                    input_emergency_contact_number AS contact_no,
                    MIN(employee_id)               AS keep_emp_id
                FROM TempUpdateEmployees
                WHERE input_emergency_contact_number IS NOT NULL
                GROUP BY input_emergency_contact_number
                HAVING COUNT(*) > 1;

                INSERT INTO TempEmployeeUpdateRemarks (employee_id, remarks)
                SELECT DISTINCT T.employee_id,
                       'Emergency contact number already exists'
                FROM TempUpdateEmployees T
                JOIN TempDupEmergency D
                      ON D.contact_no = T.input_emergency_contact_number
                WHERE T.employee_id <> D.keep_emp_id;

                
                DROP  TABLE IF EXISTS TempDupWork;
                CREATE TEMP TABLE TempDupWork AS
                SELECT
                    input_work_contact_number AS contact_no,
                    MIN(employee_id)          AS keep_emp_id
                FROM TempUpdateEmployees
                WHERE input_work_contact_number IS NOT NULL
                GROUP BY input_work_contact_number
                HAVING COUNT(*) > 1;

                INSERT INTO TempEmployeeUpdateRemarks (employee_id, remarks)
                SELECT DISTINCT T.employee_id,
                       'Work contact number already exists'
                FROM TempUpdateEmployees T
                JOIN TempDupWork D
                      ON D.contact_no = T.input_work_contact_number
                WHERE T.employee_id <> D.keep_emp_id;

              
                
    
--                START TRANSACTION;

                
                UPDATE Employee E
                SET
                    Personal_CountryCode       = COALESCE(T.input_personal_contact_country_code, E.Personal_CountryCode),
                    Personal_ContactNo         = COALESCE(T.input_personal_contact_number,        E.Personal_ContactNo),
                    Office_CountryCode         = COALESCE(T.input_work_contact_country_code,      E.Office_CountryCode),
                    Office_ContactNo           = COALESCE(T.input_work_contact_number,            E.Office_ContactNo),
                    Emergency_CountryCode      = COALESCE(T.input_emergency_contact_country_code, E.Emergency_CountryCode),
                    Emergency_ContactNo        = COALESCE(T.input_emergency_contact_number,       E.Emergency_ContactNo),
                    Emergency_ContactName      = COALESCE(T.input_emergency_contact_name,         E.Emergency_ContactName),
                    Emergency_ContactRelation  = CASE
                                                       WHEN T.input_emergency_contact_relation = 'OTHER'
                                                           THEN 'OTHER'
                                                       WHEN T.input_emergency_contact_relation IS NOT NULL
                                                           THEN T.input_emergency_contact_relation
                                                       ELSE E.Emergency_ContactRelation
                                                   END,
                    Emergency_CntOtherRelation = CASE
                                                       WHEN T.input_emergency_contact_relation = 'OTHER'
                                                           THEN COALESCE(T.input_emergency_contact_other_relation,
                                                                         E.Emergency_CntOtherRelation)
                                                       ELSE E.Emergency_CntOtherRelation
                                                   END,
                    FirstWorkingDate           = COALESCE(T.input_first_working_date,  E.FirstWorkingDate),
                    Designation                = COALESCE(T.input_designation,         E.Designation),
                    MOHREStatus                = COALESCE(T.input_mohre_status,        E.MOHREStatus),
                    GDFRAStatus                = COALESCE(T.input_gdrfa_status,        E.GDFRAStatus),
                    GDFRAStartDate             = CASE
                                                       WHEN COALESCE(T.input_gdrfa_status, E.GDFRAStatus) = 'ACTIVE'
                                                           THEN COALESCE(T.input_gdrfa_entry_date, E.GDFRAStartDate)
                                                       ELSE NULL
                                                   END,
                    GDFRAEndDate               = CASE
                                                       WHEN COALESCE(T.input_gdrfa_status, E.GDFRAStatus) = 'ACTIVE'
                                                           THEN COALESCE(T.input_gdrfa_exit_date, E.GDFRAEndDate)
                                                       ELSE NULL
                                                   END,
                    PassportCustody            = COALESCE(T.input_passport_custody,     E.PassportCustody),
                    PPCustodyReason            = CASE
                                                       WHEN COALESCE(T.input_passport_custody, E.PassportCustody) = 'EMPLOYEE'
                                                           THEN COALESCE(T.input_passport_custody_reason, E.PPCustodyReason)
                                                       ELSE NULL
                                                   END,
                    WorkLocation               = COALESCE(T.input_work_location, E.WorkLocation),
                    Updated                    = NOW(),
					E.UpdatedBy = P_LoginID
                FROM TempUpdateEmployees T     
                LEFT JOIN TempEmployeeUpdateRemarks R
                       ON R.employee_id = T.employee_id
                    
				WHERE E.EmpID = T.employee_id
                AND E.OrgID = P_OrgID
                AND R.employee_id IS NULL;

                
                UPDATE Visa V
                SET
                    VisaStatus     = COALESCE(T.input_visa_status, V.VisaStatus),
                    VisaStatusDate = COALESCE(T.input_visa_status_date, V.VisaStatusDate),
                    Updated        = NOW(),
                    V.UpdatedBy      = P_LoginID
				FROM TempUpdateEmployees T
                        
                LEFT JOIN TempEmployeeUpdateRemarks R
                       ON R.employee_id = T.employee_id
                WHERE V.EmpID = T.employee_id
                       AND V.OrgID = P_OrgID AND R.employee_id IS NULL;

                COMMIT;

          
                
      
                SELECT s.sts, s.msg INTO sts, msg
                FROM StatusMessage as s
                WHERE sm_id = 29;

                OPEN cur2 FOR SELECT employee_id,
                       MIN(remarks) AS remarks
                FROM TempEmployeeUpdateRemarks
                GROUP BY employee_id;

            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 37;  
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 20;      
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 5;           
    END;
    END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Employee_Details_Excel', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employee_dl_detail(IN p_empid character varying, IN p_loginid character varying, IN p_orgid bigint, IN p_drivinglicense_name character varying, IN p_drivinglicense_rawdata character varying, IN p_drivinglicense_id character varying, IN p_drivinglicense_issue_date character varying, IN p_drivinglicense_expiry_date character varying, IN p_drivinglicense_dob character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE
	V_Emp_UUID	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	

	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId AND OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
				SELECT Emp_UUID INTO V_Emp_UUID FROM Tmp_Employee WHERE EmpID = P_EmpID;
                
				IF (COALESCE(V_Emp_UUID, '') <> '') THEN
                BEGIN
					IF NOT EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_DrivingLicense_ID AND EmpID <> P_EmpID LIMIT 1) THEN
					BEGIN
				
				
								INSERT INTO DrivingLicense(EmpID, DName, RawData, DLNo, IssueDate, 
								ExpiryDate, CreatedBy, OrgID, DOB)
								VALUES (P_EmpID, P_DrivingLicense_Name, P_DrivingLicense_RawData, P_DrivingLicense_ID, P_DrivingLicense_Issue_Date, 
								P_DrivingLicense_Expiry_Date, P_LoginId, P_OrgId, P_DrivingLicense_DOB); 
							
								SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS empid, P_EmpID AS employeeid FROM StatusMessage as s WHERE sm_Id = 1;                                    
							END;
							ELSE
							BEGIN
--								SQL_SAFE_UPDATES := 0;
								UPDATE Tmp_DrivingLicense
								SET 
								DName 				= P_DrivingLicense_Name,
								RawData 			= P_DrivingLicense_RawData,
								DLNo				= P_DrivingLicense_Id,
								IssueDate			= P_DrivingLicense_Issue_Date,
								ExpiryDate			= P_DrivingLicense_Expiry_Date,
								UpdatedBy       	= P_LoginId,
                                OrgID				= P_OrgId,
                                DOB					= P_DrivingLicense_DOB,
								Updated				= NOW(3)
								WHERE EmpID = P_EmpID;
									
								SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS empid, P_EmpID AS employeeid FROM StatusMessage as s WHERE sm_Id = 2;
							END;
							END IF;
						END;
                    ELSE 
                    BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;
					END;
					END IF;
				END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Employee_DL_Detail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
	

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employee_docs_v1(IN p_empid character varying, IN p_loginid character varying, IN p_orgid bigint, IN p_doctype character varying, IN p_additiondocs json, IN p_imagepath character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_Emp_UUID	VARCHAR(50);  
    V_AD_UUID	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId AND OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
				SELECT Emp_UUID INTO V_Emp_UUID FROM Tmp_Employee WHERE EmpID = P_EmpID;
					
				IF(COALESCE(V_Emp_UUID, '') <> '') THEN
				BEGIN
					IF(UPPER(P_DocType)='NEW_PASSPORT') THEN
                    BEGIN
						IF NOT EXISTS(SELECT 'X' FROM Tmp_Passport WHERE EmpID = P_EmpID AND PassportStatusType = 'N' LIMIT 1) THEN
						BEGIN
							INSERT INTO Tmp_Passport(EmpID, ImagePath, PassportStatusType, CreatedBy, OrgId)
							VALUES (P_EmpID, P_ImagePath, 'N', P_LoginId, P_OrgId);
                            
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
						END;
						ELSE 
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE Tmp_Passport SET 
									ImagePath = P_ImagePath, 
									UpdatedBy   	= P_LoginId,
									Updated			= NOW(3)
							WHERE EmpID = P_EmpID AND PassportStatusType = 'N';
                            
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 2;
						END;
                        END IF;
                    END;
                    ELSE IF(UPPER(P_DocType)='OLD_PASSPORT') THEN
                    BEGIN
						IF NOT EXISTS(SELECT 'X' FROM Tmp_Passport WHERE EmpID = P_EmpID AND PassportStatusType = 'O' LIMIT 1) THEN
						BEGIN
							INSERT INTO Tmp_Passport(EmpID, ImagePath, PassportStatusType, CreatedBy, OrgId)
							VALUES (P_EmpID, P_ImagePath, 'O', P_LoginId, P_OrgId);
                            
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
						END;
						ELSE 
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE Tmp_Passport SET 
									ImagePath 		= P_ImagePath, 
									UpdatedBy   	= P_LoginId,
									Updated			= NOW(3) 
							WHERE EmpID = P_EmpID AND PassportStatusType = 'O';
                            
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 2;
						END;
                        END IF;
                    END;
                    ELSE IF(UPPER(P_DocType)='VISA') THEN
                    BEGIN
						IF NOT EXISTS(SELECT 'X' FROM Tmp_Visa WHERE EmpID = P_EmpID LIMIT 1) THEN
						BEGIN
							INSERT INTO Tmp_Visa(EmpID, ImagePath, CreatedBy, OrgId)
							VALUES (P_EmpID, P_ImagePath, P_LoginId, P_OrgId);
                            
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
						END;
						ELSE 
						BEGIN 
--							SQL_SAFE_UPDATES := 0;
							UPDATE Tmp_Visa SET  
									ImagePath   	= P_ImagePath,
									UpdatedBy   	= P_LoginId,
									Updated			= NOW(3)
							WHERE EmpID = P_EmpID; 
                            
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 2;
						END;
                        END IF;
                    END;
                    ELSE IF(UPPER(P_DocType)='DRIVING_LICENSE') THEN
                    BEGIN
						IF NOT EXISTS(SELECT 'X' FROM Tmp_DrivingLicense WHERE EmpID = P_EmpID LIMIT 1) THEN
						BEGIN
							INSERT INTO Tmp_DrivingLicense(EmpID, ImagePath, CreatedBy, OrgId)
							VALUES (P_EmpID, P_ImagePath, P_LoginId, P_OrgId); 
                            
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
						END;
						ELSE 
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE Tmp_DrivingLicense SET  
									ImagePath   	= P_ImagePath,
									UpdatedBy   	= P_LoginId,
									Updated			= NOW(3)
							WHERE EmpID = P_EmpID;
                            
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 2;
						END;
                        END IF;
                    END;
                    ELSE IF(UPPER(P_DocType)='EMIRATESID') THEN
                    BEGIN
						IF NOT EXISTS(SELECT 'X' FROM Tmp_Emirates WHERE EmpID = P_EmpID LIMIT 1) THEN
						BEGIN
							INSERT INTO Tmp_Emirates(EmpID, ImagePath, CreatedBy, OrgId)
							VALUES (P_EmpID, P_ImagePath, P_LoginId, P_OrgId); 

                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
						END;
						ELSE 
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE Tmp_Emirates SET  
									ImagePath   	= P_ImagePath,
									UpdatedBy   	= P_LoginId,
									Updated			= NOW(3)
							WHERE EmpID = P_EmpID;
                            
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 2;
						END;
                        END IF;
                    END;
				    ELSE IF EXISTS(SELECT 'X' FROM LookupType WHERE TypeName = 'DCTYP' AND UPPER(ValueDescr) = UPPER(P_DocType)) THEN
                    BEGIN
						
--							DROP TEMPORARY TABLE IF EXISTS TempDocPaths;
--							CREATE TEMPORARY TABLE TempDocPaths
--							AS SELECT UPPER(REPLACE(UUID(), '-','')) AS AD_UUID, DocPath FROM LATERAL
--							(
-- SELECT (json_data->>')::VARCHAR(1000) AS DocPath
--							FROM (SELECT JSONB_PATH_QUERY(P_AdditionDocs::JSONB, "$[*]") json_data) t)jt;  

							 DROP TABLE IF EXISTS TempDocPaths;

							CREATE TEMP TABLE TempDocPaths AS
							SELECT 
							    upper(replace(gen_random_uuid()::text,'-','')) AS AD_UUID,
							    jsonb_array_elements_text(P_AdditionDocs::jsonb) AS DocPath;  
							
						 	INSERT INTO Tmp_AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgId)
                            SELECT AD_UUID, P_EmpID, P_DocType, DocPath, P_LoginId, P_OrgId FROM TempDocPaths;
                            
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
                            
                            OPEN cur2 FOR SELECT AD_UUID AS id, DocPath AS name FROM TempDocPaths;
                    END;
                    ELSE
                    BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 35;
                    END;
                    END IF;
                    END IF;
                    END IF;
                    END IF;
                    END IF;
                    END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 34;                 
				END;
				END IF;
            END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
        END;
        ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
    END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Employee_Docs_V1', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
   	 
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employee_emiratesdetail(IN p_empid character varying, IN p_loginid character varying, IN p_orgid bigint, IN p_emirates_name character varying, IN p_emirates_rawdata character varying, IN p_emirates_id character varying, IN p_emirates_issue_date character varying, IN p_emirates_expiry_date character varying, IN p_emirates_dob character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_Emp_UUID	VARCHAR(50);
    V_EmpID		VARCHAR(45);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId AND OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
				SELECT Emp_UUID INTO V_Emp_UUID FROM Tmp_Employee WHERE EmpID = P_EmpID;
                
				IF (COALESCE(V_Emp_UUID, '') <> '') THEN
				BEGIN
					IF NOT EXISTS(SELECT 'X' FROM Emirates WHERE EMID = P_Emirates_Id AND EmpID <> P_EmpID LIMIT 1) THEN
					BEGIN
						IF NOT EXISTS(SELECT 'X' FROM Tmp_Emirates WHERE EmpID = P_EmpID LIMIT 1) THEN
						BEGIN
							INSERT INTO Tmp_Emirates(EmpID, EMName, RawData, EMID, IssueDate, 
							ExpiryDate, CreatedBy, OrgID, DOB)
							VALUES (P_EmpID, P_Emirates_Name, P_Emirates_RawData, P_Emirates_Id, P_Emirates_Issue_Date , 
							P_Emirates_Expiry_Date, P_LoginId, P_OrgId, P_Emirates_DOB);
							
							SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS empid, P_EmpID AS employeeid FROM StatusMessage as s WHERE sm_Id = 1;                                    
						END;
						ELSE
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE Tmp_Emirates
							SET 
							EMName 			= P_Emirates_Name,
							RawData 		= P_Emirates_RawData,
							EMID			= P_Emirates_Id,
							IssueDate		= P_Emirates_Issue_Date,
							ExpiryDate		= P_Emirates_Expiry_Date,
							UpdatedBy       = P_LoginId,
                            OrgID			= P_OrgId,
                            DOB				= P_Emirates_DOB,
							Updated			= NOW(3)
							WHERE EmpID = P_EmpID;
								
							SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS empid, P_EmpID AS employeeid FROM StatusMessage as s WHERE sm_Id = 2;
						END;
						END IF;						
					END; 
					ELSE 
					BEGIN
						SELECT 400 AS sts, 'Emirates already exists' msg;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT 400 AS s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Employee_EmiratesDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

	

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employee_passportdetail(IN p_empid character varying, IN p_loginid character varying, IN p_orgid bigint, IN p_ispassport_old_upload smallint, IN p_ispassport_new_upload smallint, IN p_passport_old_rawdata character varying, IN p_passport_old_name character varying, IN p_passport_old_id character varying, IN p_passport_old_issue_date character varying, IN p_passport_old_expiry_date character varying, IN p_passport_old_dob character varying, IN p_passport_old_address character varying, IN p_passport_new_name character varying, IN p_passport_new_rawdata character varying, IN p_passport_new_id character varying, IN p_passport_new_issue_date character varying, IN p_passport_new_expiry_date character varying, IN p_passport_new_dob character varying, IN p_passport_new_address character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_Emp_UUID	VARCHAR(50);
    V_EmpID		VARCHAR(45);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN 
    
	
	
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId AND OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
				SELECT Emp_UUID INTO V_Emp_UUID FROM Tmp_Employee WHERE EmpID = P_EmpID;
					
				IF(COALESCE(V_Emp_UUID, '') <> '') THEN
				BEGIN
					START TRANSACTION;
					IF(P_IsPassport_Old_Upload = 1) THEN
					BEGIN 
						IF NOT EXISTS(SELECT 'X' FROM Passport WHERE PPNo = P_Passport_Old_Id AND EmpID <> P_EmpID) THEN
						BEGIN
							IF NOT EXISTS(SELECT 'X' FROM Tmp_Passport WHERE EmpID = P_EmpID AND PassportStatusType = 'O' LIMIT 1) THEN
							BEGIN
								INSERT INTO Tmp_Passport(EmpID, RawData, PName, PPNo, IssueDate, 
								ExpiryDate, PassportStatusType, CreatedBy, OrgID, DOB, Address )
								VALUES (P_EmpID, P_Passport_Old_RawData, P_Passport_Old_Name, P_Passport_Old_Id, P_Passport_Old_Issue_Date,
								P_Passport_Old_Expiry_Date, 'O', P_LoginId, P_OrgId, P_Passport_Old_Dob, P_Passport_Old_Address);
							END;
							ELSE 
							BEGIN
--								SQL_SAFE_UPDATES := 0;
								UPDATE Tmp_Passport 
                                SET 
								PPNo 			= P_Passport_Old_Id, 
								RawData 		= P_Passport_Old_RawData,
								PName 			= P_Passport_Old_Name,
								IssueDate		= P_Passport_Old_Issue_Date,
								ExpiryDate		= P_Passport_Old_Expiry_Date,
								UpdatedBy   	= P_LoginId,
								OrgID			= P_OrgID,
								Updated			= NOW(3),
                                DOB             = P_Passport_Old_Dob,
                                Address         = P_Passport_Old_Address
								WHERE EmpID = P_EmpID AND PassportStatusType = 'O';
							END;
							END IF;
						END;
						ELSE
						BEGIN
							SELECT 400 AS sts, 'Old PassportID already exists' msg;
						END;
						END IF;
					END;
					END IF; 
                    IF (P_IsPassport_New_Upload = 1) THEN
					BEGIN
						IF NOT EXISTS(SELECT 'X' FROM Passport WHERE PPNo = P_Passport_New_Id AND PassportStatusType = 'N' AND EmpID <> P_EmpID) THEN
						BEGIN
							IF NOT EXISTS(SELECT 'X' FROM Tmp_Passport WHERE EmpID = P_EmpID AND PassportStatusType = 'N' LIMIT 1) THEN
							BEGIN 
								INSERT INTO Tmp_Passport(EmpID, RawData, PName, PPNo, IssueDate, 
								ExpiryDate, PassportStatusType, CreatedBy, OrgID, DOB, Address )
								VALUES (P_EmpID, P_Passport_New_RawData, P_Passport_New_Name, P_Passport_New_Id, P_Passport_New_Issue_Date,
								P_Passport_New_Expiry_Date, 'N', P_LoginId, P_OrgId, P_Passport_New_Dob, P_Passport_New_Address);
							END;
							ELSE 
							BEGIN
--								SQL_SAFE_UPDATES := 0;
								UPDATE Tmp_Passport
								SET 
								PPNo 		= P_Passport_New_Id,
								RawData 	= P_Passport_New_RawData,
								PName 		= P_Passport_New_Name,
								IssueDate	= P_Passport_New_Issue_Date,
								ExpiryDate	= P_Passport_New_Expiry_Date,
								UpdatedBy   = P_LoginId,
                                OrgID		= P_OrgID,
								Updated		= NOW(3),
								DOB         = P_Passport_New_Dob,
                                Address     = P_Passport_New_Address
								WHERE EmpID = P_EmpID AND PassportStatusType = 'N';
							END;
							END IF;
						END;
						ELSE
						BEGIN
							OPEN cur2 FOR SELECT 400 AS sts, 'New PassportID already exists' msg;
						END;
						END IF;
					END;
					END IF;  
                    COMMIT;
					
                    SELECT sts, (CASE WHEN COALESCE(P_EmpID, '') = '' THEN msg ELSE 'Update Success' END) msg, V_Emp_UUID AS empid, P_EmpID AS employeeid
                    FROM StatusMessage as s WHERE sm_Id = 1;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;                 
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;
    

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Employee_PassportDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employee_statusdetails_excel(IN p_loginid character varying, IN p_orgid bigint, IN p_employeestatus json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE 
	V_OrgID 				BIGINT;
    V_Count_1				INT;
    V_Count_2				INT;
 	V_ES_UUID 				VARCHAR(50);
	V_StatusCode 			VARCHAR(50);
 	V_StatusSubCode 		VARCHAR(50);
 	V_StartDate 			VARCHAR(50);
 	V_EndDate 				VARCHAR(50);
 	V_LastLiveDate 			VARCHAR(50);
 	V_SubCodeReason 		VARCHAR(300);
 	V_StatusRemarks 		VARCHAR(300);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
	
	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
--				DROP  TABLE IF EXISTS TempEmployeeStatusCodesExcel;
--				CREATE TEMPORARY TABLE TempEmployeeStatusCodesExcel
--				SELECT JT.EmpID, StatusCode, StatusSubCode, SubCodeReason, StatusDate, 
--                LeftDate, StartDate, EndDate, LastLiveDate, StatusRemarks  
--                FROM LATERAL
--				( SELECT
--					 					(json_data->>')::VARCHAR(50) AS EmpID,
--									(json_data->>')::VARCHAR(50) AS StatusCode,
--								(json_data->>')::VARCHAR(50) AS StatusSubCode,
--						 		(json_data->>')::VARCHAR(50) AS SubCodeReason,
--									(json_data->>')::VARCHAR(50) AS StatusDate,
--						 			(json_data->>')::VARCHAR(50) AS LeftDate,
--					 				(json_data->>')::VARCHAR(50) AS StartDate,
--						 				(json_data->>')::VARCHAR(50) AS EndDate,
--						 		(json_data->>')::VARCHAR(50) AS LastLiveDate,
--								(json_data->>')::VARCHAR(50) AS StatusRemarks
--FROM (SELECT JSONB_PATH_QUERY(P_EmployeeStatus::JSONB, "$[*]") json_data) t) AS JT;

				DROP TABLE IF EXISTS TempEmployeeStatusCodesExcel;

				CREATE TEMP TABLE TempEmployeeStatusCodesExcel AS
				SELECT
				    employee_id        AS EmpID,
				    code               AS StatusCode,
				    sub_code           AS StatusSubCode,
				    other_sub_code     AS SubCodeReason,
				    status_date        AS StatusDate,
				    left_date          AS LeftDate,
				    vacation_start_date AS StartDate,
				    vacation_end_date   AS EndDate,
				    last_live_date     AS LastLiveDate,
				    remarks            AS StatusRemarks
				FROM jsonb_to_recordset(P_EmployeeStatus::jsonb) AS jt(
				    employee_id VARCHAR(50),
				    code VARCHAR(50),
				    sub_code VARCHAR(50),
				    other_sub_code VARCHAR(50),
				    status_date VARCHAR(50),
				    left_date VARCHAR(50),
				    vacation_start_date VARCHAR(50),
				    vacation_end_date VARCHAR(50),
				    last_live_date VARCHAR(50),
				    remarks VARCHAR(50)
				);
								
                
                
                
			
				
				
				DROP  TABLE IF EXISTS TempEmployeeStatusCODExcel;
				CREATE TEMP TABLE TempEmployeeStatusCODExcel
				AS SELECT * FROM 
				(
					SELECT T.EmpID AS Employee_ID, T.StatusCode AS Status_Code, 
					CASE WHEN T.StatusCode <> 'LIVE' THEN T.StatusSubCode ELSE NULL END AS Status_Sub_Code, 
					CASE WHEN T.StatusCode = 'NOT_LIVE' AND T.StatusSubCode = 'LEFT' THEN T.LeftDate 
					WHEN T.StatusCode = 'NOT_LIVE' AND T.StatusSubCode = 'VACATION' THEN T.StartDate ELSE T.StatusDate END AS Start_Date,
					CASE WHEN T.StatusCode = 'NOT_LIVE' AND T.StatusSubCode = 'VACATION' THEN T.EndDate ELSE NULL END AS End_Date,
					T.LastLiveDate AS Last_Live_Date, CASE WHEN T.StatusSubCode = 'OTHERS' THEN T.SubCodeReason ELSE NULL END AS Sub_Code_Reason, 
					CASE WHEN T.StatusCode <> 'LIVE' THEN T.StatusRemarks ELSE NULL END AS Status_Remarks
					FROM TempEmployeeStatusCodesExcel T
					WHERE T.EmpID IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A')
				)TE
				LEFT JOIN LATERAL
				(
					SELECT ESH_ID, EmpID, StatusCode, StatusSubCode, 
					StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks
					FROM EmployeeStatus_Logs EL
					WHERE COALESCE(EL.EmpID, '') = TE.Employee_ID
					ORDER BY EL.ESH_ID DESC LIMIT 1
				)A ON 1=1
				WHERE (COALESCE(A.StatusCode, '') = '') OR ((TE.Status_Code <> COALESCE(A.StatusCode, ''))
				OR (TE.Status_Sub_Code <> COALESCE(A.StatusSubCode, ''))
				OR (TE.Start_Date <> COALESCE(A.StartDate, ''))
				OR (TE.End_Date <> COALESCE(A.EndDate, ''))
				OR (TE.Last_Live_Date <> COALESCE(A.LastLiveDate, ''))
				OR (TE.Sub_Code_Reason <> COALESCE(A.SubCodeReason, ''))
				OR (TE.Status_Remarks <> COALESCE(A.StatusRemarks, '')));
			
				
			
				DROP  TABLE IF EXISTS TempEmployeeClientDetailsExcel;
				CREATE TEMP TABLE TempEmployeeClientDetailsExcel(employee_id VARCHAR(50), remarks VARCHAR(100));
				
				INSERT INTO TempEmployeeClientDetailsExcel(employee_id, remarks)
				SELECT EmpID AS employee_id, 'Invalid EmployeeID' AS remarks
				FROM TempEmployeeStatusCodesExcel WHERE EmpID NOT IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A');
				
				INSERT INTO TempEmployeeClientDetailsExcel(employee_id, remarks)
				SELECT TE.EmpID AS employee_id, 'Cannot update employee status to Pipeline' AS remarks
				FROM TempEmployeeStatusCodesExcel TE
				LEFT JOIN Employee E ON E.EmpID = TE.EmpID AND E.OrgID = P_OrgID AND E.RowStatus = 'A'
				WHERE (COALESCE(E.Client_UUID, '') <> '' AND TE.StatusCode = 'PIPELINE');

                INSERT INTO TempEmployeeClientDetailsExcel(employee_id, remarks)
				SELECT EmpID AS employee_id, 'This Employee status already exists' AS remarks 
                FROM TempEmployeeStatusCodesExcel
                WHERE EmpID NOT IN (SELECT Employee_ID FROM TempEmployeeStatusCODExcel);
                
--				START TRANSACTION;
--				SQL_SAFE_UPDATES := 0;
--				UPDATE Employee E
--				LEFT JOIN TempEmployeeStatusCODExcel TE ON E.EmpID = TE.Employee_ID 
--				SET 
--				StatusCode		= TE.Status_Code,
--				StatusSubCode		= CASE WHEN TE.Status_Code <> 'LIVE' THEN TE.Status_Sub_Code ELSE NULL END, 
--				StatusRemarks		= CASE WHEN TE.StatusCode <> 'LIVE' THEN TE.Status_Remarks ELSE NULL END,
--				Updated			= NOW(3),
--				E.UpdatedBy			= P_LoginID
--				WHERE ((COALESCE(E.Client_UUID, '') <> '' AND TE.Status_Code <> 'PIPELINE')
--				OR(COALESCE(E.Client_UUID, '') = '' AND TE.Status_Code <> 'LIVE'));


				UPDATE Employee E
				SET 
				    StatusCode = TE.Status_Code,
				    StatusSubCode = CASE 
				                        WHEN TE.Status_Code <> 'LIVE' 
				                        THEN TE.Status_Sub_Code 
				                        ELSE NULL 
				                    END,
				    StatusRemarks = CASE 
				                        WHEN TE.Status_Code <> 'LIVE' 
				                        THEN TE.Status_Remarks 
				                        ELSE NULL 
				                    END,
				    Updated = CURRENT_TIMESTAMP,
				    UpdatedBy = P_LoginID
				FROM TempEmployeeStatusCODExcel TE
				WHERE (E.EmpID = TE.Employee_ID OR TE.Employee_ID IS NULL)
				AND (
				    (COALESCE(E.Client_UUID, '') <> '' AND TE.Status_Code <> 'PIPELINE')
				    OR
				    (COALESCE(E.Client_UUID, '') = '' AND TE.Status_Code <> 'LIVE')
				);
				
				INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, 
				StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
				SELECT UPPER(REPLACE(UUID(), '-', '')), TE.Employee_ID, TE.Status_Code, 
				CASE WHEN TE.Status_Code <> 'LIVE' THEN TE.Status_Sub_Code ELSE NULL END,
				TE.Start_Date, TE.End_Date,
				TE.Last_Live_Date, CASE WHEN TE.Status_Sub_Code = 'OTHERS' THEN TE.Sub_Code_Reason ELSE NULL END, 
				CASE WHEN TE.Status_Code <> 'LIVE' THEN TE.Status_Remarks ELSE NULL END, P_OrgID, P_LoginID
				FROM TempEmployeeStatusCODExcel TE
				INNER JOIN Employee E ON E.EmpID = TE.Employee_ID AND E.OrgID = P_OrgID AND E.RowStatus = 'A' 
				
				WHERE ((COALESCE(E.Client_UUID, '') <> '' AND TE.Status_Code <> 'PIPELINE')
				OR(COALESCE(E.Client_UUID, '') = '' AND TE.Status_Code <> 'LIVE'));
				

				UPDATE AssetDetails A
				SET
				StatusCode 		= CASE WHEN TE.Status_Code = 'LIVE' THEN 'UTILIZED' ELSE 'NON_UTILIZED' END,
				StatusSubCode 	= NULL,
                StatusAssignDate	= CURRENT_DATE,
				LastUpdated		= NOW(),
				A.UpdatedBy			= P_LoginID
				FROM TempEmployeeStatusCODExcel TE WHERE A.EmpID = TE.Employee_ID
				AND A.OrgID = P_OrgID;
                                        
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
--				COMMIT;
                
				INSERT INTO TempEmployeeClientDetailsExcel(employee_id, remarks)
				SELECT TE.EmpID AS employee_id, 'Employee status code must be either Not Live or Pipeline' AS remarks
				FROM TempEmployeeStatusCodesExcel TE
                LEFT JOIN Employee E ON E.EmpID = TE.EmpID AND E.OrgID = P_OrgID AND E.RowStatus = 'A'
				WHERE ((COALESCE(E.Client_UUID, '') = '' AND TE.StatusCode = 'LIVE'));
                
				SELECT DISTINCT employee_id, remarks		
				FROM TempEmployeeClientDetailsExcel
				
				ORDER BY employee_id;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Employee_StatusDetails_Excel', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employee_userdetail_v2(IN p_empid character varying, IN p_loginid character varying, IN p_orgid bigint, IN p_roleid character varying, IN p_userpassword character varying, IN p_userpasscode character varying, IN p_savemode character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_Emp_UUID				VARCHAR(50);
 	V_RoleID 				VARCHAR(64);
 	V_EmailID				VARCHAR(50);
    V_Ename					VARCHAR(50);
 	V_Permanent_ContactNo	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;
	

BEGIN
    
	
    
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId AND OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
				SELECT Emp_UUID, EmailID , Ename, Permanent_ContactNo 
                INTO V_Emp_UUID, V_EmailID , V_Ename, V_Permanent_ContactNo 
                FROM Employee 
                WHERE EmpID = P_EmpID AND OrgId = P_OrgId AND RowStatus = 'A' LIMIT 1;
				
                IF (COALESCE(V_Emp_UUID, '') <> '') THEN
				BEGIN
					IF (LOWER(P_Savemode) = 'create') THEN
					BEGIN
							IF NOT EXISTS(SELECT 'X' FROM UserDetail WHERE UserName = V_EmailID LIMIT 1) THEN
							BEGIN
									INSERT INTO UserDetail(UserId, UserName, UserPassword, UserType, UserStatus, DisplayName, 
									ContactNumber, OrgId, CreatedBy, RoleId, Passcode)
									VALUES(V_Emp_UUID,V_EmailID,P_UserPassword,3, 'A',V_Ename,
									V_Permanent_ContactNo,P_OrgId,P_LoginId,P_RoleId,P_UserPasscode);
							END;
							ELSE
							BEGIN
--									SQL_SAFE_UPDATES := 0;
									UPDATE UserDetail
									SET
									RoleId  		= P_RoleId,
									UserPassword    = CASE 
														WHEN UserPassword IS NULL OR UserPassword = '' 
														THEN P_UserPassword 
														ELSE UserPassword 
														END,
									Passcode   		= CASE 
														WHEN Passcode IS NULL OR Passcode = '' 
														THEN P_UserPasscode 
														ELSE Passcode 
														END
									WHERE UserName = V_EmailID AND OrgId = P_OrgId;
							END;
							END IF;

						
						SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS emp_uuid, P_EmpID AS empid FROM StatusMessage as s WHERE sm_Id = 1;  
					END;
					ELSE IF (LOWER(P_Savemode) = 'modify') THEN
					BEGIN
				
--						SQL_SAFE_UPDATES := 0;
						UPDATE UserDetail
						SET
						RoleId  		= P_RoleId,
						UserPassword    = CASE 
											WHEN UserPassword IS NULL OR UserPassword = '' 
											THEN P_UserPassword 
											ELSE UserPassword 
											END,
						Passcode   		= CASE 
											WHEN Passcode IS NULL OR Passcode = '' 
											THEN P_UserPasscode 
											ELSE Passcode 
											END
						WHERE UserName = V_EmailID AND OrgId = P_OrgId;
                
			
						SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS emp_uuid, P_EmpID AS empid FROM StatusMessage as s WHERE sm_Id = 2;  
					END;
					ELSE 
					BEGIN
						SELECT sts, 'Invalid Savemode' msg FROM StatusMessage as s WHERE sm_id = 26;
					END;
					END IF;
					END IF;
				END;
				ELSE 
                BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;
                END;
                END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Employee_UserDetail_V2', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
    
					
                        
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employee_visadetail(IN p_empid character varying, IN p_loginid character varying, IN p_orgid bigint, IN p_visa_name character varying, IN p_visa_rawdata character varying, IN p_visa_id character varying, IN p_visa_issue_date character varying, IN p_visa_expiry_date character varying, IN p_uid character varying, IN p_sponsor character varying, IN p_visa_dob character varying, IN p_visa_profession character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_Emp_UUID	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId AND OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
				SELECT Emp_UUID INTO V_Emp_UUID FROM Tmp_Employee WHERE EmpID = P_EmpID;
                
				IF (COALESCE(V_Emp_UUID, '') <> '') THEN
				BEGIN
					IF NOT EXISTS(SELECT 'X' FROM Visa WHERE VisaId = P_Visa_Id AND EmpID <> P_EmpID LIMIT 1) THEN
					BEGIN
						IF NOT EXISTS(SELECT 'X' FROM Tmp_Visa WHERE EmpID = P_EmpID LIMIT 1) THEN
						BEGIN
							INSERT INTO Tmp_Visa(EmpID, VName, RawData, VisaID, IssueDate, 
							ExpiryDate, CreatedBy, OrgID, UID, Sponsor, DOB, Profession)
							VALUES (P_EmpID, P_Visa_Name, P_Visa_RawData, P_Visa_Id, P_Visa_Issue_Date, 
							P_Visa_Expiry_Date, P_LoginId, P_OrgId, P_Uid, P_Sponsor, P_Visa_DOB, P_Visa_Profession);
							
							SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS empid, P_EmpID AS employeeid FROM StatusMessage as s WHERE sm_Id = 1;                                    
						END;
						ELSE
						BEGIN
--							SQL_SAFE_UPDATES := 0;
							UPDATE Tmp_Visa
							SET 
							VName 			= P_Visa_Name,
							RawData 		= P_Visa_RawData,
							VisaID			= P_Visa_Id,
							IssueDate		= P_Visa_Issue_Date,
							ExpiryDate		= P_Visa_Expiry_Date,
							UpdatedBy       = P_LoginId,
                            OrgID			= P_OrgId,
							Updated			= NOW(),
                            UID             = P_Uid,
                            Sponsor         = P_Sponsor,
                            DOB				= P_Visa_DOB,
                            Profession		= P_Visa_Profession
							WHERE EmpID = P_EmpID;
								
							SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS empid, P_EmpID AS employeeid FROM StatusMessage as s WHERE sm_Id = 2;
						END;
						END IF;						
					END; 
					ELSE 
					BEGIN
						SELECT 400 AS sts, 'Visa already exists' msg;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT 400 AS s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 25;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Employee_VisaDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
	

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employeedetail_v1(IN p_empid character varying, IN p_loginid character varying, IN p_orgid bigint, IN p_ename character varying, IN p_maritalstatus character varying, IN p_emailid character varying, IN p_nationality integer, IN p_contactnumber character varying, IN p_designation character varying, IN p_pincode integer, IN p_address1 character varying, IN p_address2 character varying, IN p_state integer, IN p_savemode character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_Emp_UUID 		VARCHAR(100);
    V_EmpID			VARCHAR(45);
    V_OrgCode		VARCHAR(100);
    V_Flag 			SMALLINT DEFAULT 0;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	
	
    
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId AND OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
				IF (LOWER(P_Savemode) = 'create') THEN
                BEGIN                
--                    SQL_SAFE_UPDATES := 0;
                    DELETE FROM Tmp_Employee WHERE EmailId = P_EmailId AND RowStatus = 'A'
						 AND EmailId NOT IN (SELECT EmailId FROM Employee WHERE EmailId = P_EmailId AND RowStatus = 'A');                    
                    
					IF NOT EXISTS(SELECT 'X' FROM Tmp_Employee WHERE EmailId = P_EmailId AND RowStatus = 'A' LIMIT 1)  THEN
									
					BEGIN
--                       SQL_SAFE_UPDATES := 0;
						DELETE FROM Tmp_Employee 
						WHERE ContactNumber = P_ContactNumber AND RowStatus = 'A'
						AND ContactNumber NOT IN (SELECT ContactNumber FROM Employee WHERE ContactNumber = P_ContactNumber AND RowStatus = 'A');

                        IF NOT EXISTS(SELECT 'X' FROM Tmp_Employee WHERE ContactNumber = P_ContactNumber AND RowStatus = 'A' LIMIT 1)  THEN
								
						BEGIN						
                            V_Emp_UUID := UPPER(REPLACE(UUID(), '-', ''));
                            
                            SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1;
							
                            SELECT EmpID INTO V_EmpID FROM Tmp_Employee WHERE OrgID = P_OrgId AND RowStatus = 'A' ORDER BY E_ID DESC LIMIT 1;
                            
                            IF (COALESCE(V_EmpID, '') = '') THEN
                            BEGIN
								V_EmpID := CONCAT(V_OrgCode,'0000');
                            END;
                            END IF;
                            
							V_EmpID := CASE 
							WHEN CAST(SUBSTR(V_EmpID, 4) AS INT) <= 9 THEN CONCAT(V_OrgCode,'000', SUBSTR(V_EmpID, 4)+1)
							WHEN CAST(SUBSTR(V_EmpID, 4) AS INT) <= 99 THEN CONCAT(V_OrgCode,'00', SUBSTR(V_EmpID, 4)+1)
							WHEN CAST(SUBSTR(V_EmpID, 4) AS INT) <= 999 THEN CONCAT(V_OrgCode,'0', SUBSTR(V_EmpID, 4)+1)
							WHEN CAST(SUBSTR(V_EmpID, 4) AS INT) <= 9999 THEN CONCAT(V_OrgCode, SUBSTR(V_EmpID, 4))  END;
                            
							INSERT INTO Tmp_Employee(Emp_UUID, EmpID, EName, MaritalStatus, EmailID, Nationality, 
							ContactNumber, Designation, ZipCode, Address1, Address2, CreatedBy, StepStatus, OrgID, State)
							VALUES (V_Emp_UUID, V_EmpID, P_EName,  P_MaritalStatus, P_EmailId, P_Nationality, 
							P_ContactNumber, P_Designation, P_Pincode, P_Address1, P_Address2, P_LoginId, 1, P_OrgId, P_State);
							
							SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS emp_uuid, V_EmpID AS empid FROM StatusMessage as s WHERE sm_id = 1;
						END;  
						ELSE  
						BEGIN  
							SELECT s.sts, s.msg INTO sts, msg, 'ENTER' AS ERR FROM StatusMessage as s WHERE sm_id = 18;
						END;  
						END IF;
					END;  
					ELSE  
					BEGIN  
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 17;
					END;  
					END IF;
                END;
                ELSE IF (LOWER(P_Savemode) = 'modify') THEN
                BEGIN
					SELECT Emp_UUID INTO V_Emp_UUID FROM Tmp_Employee WHERE EmpID = P_EmpID AND RowStatus = 'A' LIMIT 1;
                    
--					SQL_SAFE_UPDATES := 0;
					UPDATE Tmp_Employee
					SET	
                    EName 			= P_EName, 		
					MaritalStatus	= P_MaritalStatus,
					Nationality		= P_Nationality,
					Designation     = P_Designation,
					ZipCode			= P_Pincode,
					Address1		= P_Address1,
					Address2		= P_Address2,
					UpdatedBy       = P_LoginId,
					Updated			= NOW(),
                    State           = P_State
					WHERE EmpID	= P_EmpID AND RowStatus = 'A';
                    
                   
                    
					SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS emp_uuid, P_EmpID AS empid FROM StatusMessage as s WHERE sm_Id = 2;

                END;
                ELSE
                BEGIN
					SELECT sts, 'Invalid Savemode' msg FROM StatusMessage as s WHERE sm_id = 26;
                END;
				END IF;
                END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;

		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;
	
	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_EmployeeDetail_V1', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;




END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employeedetail_v2(IN p_empid character varying, IN p_loginid character varying, IN p_orgid bigint, IN p_ename character varying, IN p_maritalstatus character varying, IN p_emailid character varying, IN p_nationality integer, IN p_designation character varying, IN p_pincode integer, IN p_address1 character varying, IN p_address2 character varying, IN p_savemode character varying, IN p_office_countrycode character varying, IN p_office_contactno character varying, IN p_office_alternateno character varying, IN p_permanent_countrycode character varying, IN p_permanent_contactno character varying, IN p_permanent_alternateno character varying, IN p_emp_master_refid bigint, IN p_state integer, IN p_sponsor character varying, IN p_clientid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE V_Emp_UUID 		VARCHAR(100);
    V_EmpID			VARCHAR(45);
    V_OrgCode		VARCHAR(100);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	
    
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId AND OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
				IF (LOWER(P_Savemode) = 'create') THEN
				BEGIN   
			 
                    
					V_Emp_UUID := UPPER(REPLACE(UUID(), '-', ''));
						
					SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1;
					
					SELECT EmpID INTO V_EmpID FROM Tmp_Employee WHERE OrgID = P_OrgId AND RowStatus = 'A' ORDER BY E_ID DESC LIMIT 1;
					
					IF (COALESCE(V_EmpID, '') = '') THEN
					BEGIN
						V_EmpID := CONCAT(V_OrgCode,'0000');
					END;
					END IF;
					
					V_EmpID := CASE 
					WHEN CAST(SUBSTR(V_EmpID, 4) AS INT) <= 9 THEN CONCAT(V_OrgCode,'000', SUBSTR(V_EmpID, 4)+1)
					WHEN CAST(SUBSTR(V_EmpID, 4) AS INT) <= 99 THEN CONCAT(V_OrgCode,'00', SUBSTR(V_EmpID, 4)+1)
					WHEN CAST(SUBSTR(V_EmpID, 4) AS INT) <= 999 THEN CONCAT(V_OrgCode,'0', SUBSTR(V_EmpID, 4)+1)
					WHEN CAST(SUBSTR(V_EmpID, 4) AS INT) <= 9999 THEN CONCAT(V_OrgCode, SUBSTR(V_EmpID, 4))  END;
					
					INSERT INTO Tmp_Employee(Emp_UUID, EmpID, EName, MaritalStatus, EmailID, Nationality, 
					Designation, ZipCode, Address1, Address2, CreatedBy, StepStatus, OrgID,
					Office_CountryCode, Office_ContactNo, Office_AlternateNo, Permanent_CountryCode, 
					Permanent_ContactNo, Permanent_AlternateNo, Emp_Master_RefID, State, Sponsor, ClientID)
					VALUES (V_Emp_UUID, V_EmpID, P_EName,  P_MaritalStatus, P_EmailId, P_Nationality, 
					P_Designation, P_Pincode, P_Address1, P_Address2, P_LoginId, 1, P_OrgId,
					P_Office_CountryCode, P_Office_contactno, P_Office_alternateno, P_Permanent_countrycode,
					P_Permanent_contactno, P_Permanent_alternateno, P_Emp_Master_RefID, P_State, P_Sponsor, P_ClientID);
					
					SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS emp_uuid, V_EmpID AS empid FROM StatusMessage as s WHERE sm_id = 1;
				END;   
                
		
        
				ELSE IF (LOWER(P_Savemode) = 'modify') THEN
				BEGIN
					SELECT Emp_UUID INTO V_Emp_UUID FROM Tmp_Employee WHERE EmpID = P_EmpID AND RowStatus = 'A' LIMIT 1;
					
--					SQL_SAFE_UPDATES := 0;
					UPDATE Tmp_Employee
					SET	
					EName 					= P_EName, 				
					MaritalStatus			= P_MaritalStatus,
					Nationality				= P_Nationality,
					Designation     		= P_Designation,
					ZipCode					= P_Pincode,
					Address1				= P_Address1,
					Address2				= P_Address2,
					UpdatedBy       		= P_LoginId,
					Updated					= NOW(3),
					Office_CountryCode	 	= P_Office_CountryCode,
					Office_ContactNo		= P_Office_contactno,
					Office_AlternateNo 		= P_Office_alternateno,
					Permanent_CountryCode 	= P_Permanent_countrycode,
					Permanent_ContactNo     = P_Permanent_contactno,
					Permanent_AlternateNo   = P_Permanent_alternateno,
					Emp_Master_RefID 		= P_Emp_Master_RefID,
					State                   = P_State,
					Sponsor					= P_Sponsor,
					ClientID				= P_ClientID
					WHERE EmpID	= P_EmpID AND RowStatus = 'A';
					
				
					
					SELECT s.sts, s.msg INTO sts, msg, V_Emp_UUID AS emp_uuid, P_EmpID AS empid FROM StatusMessage as s WHERE sm_Id = 2;
				END;
				ELSE
				BEGIN
					SELECT sts, 'Invalid Savemode' msg FROM StatusMessage as s WHERE sm_id = 26;
				END;
				END IF;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_EmployeeDetail_V2', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_employeestatus_details(IN p_loginid character varying, IN p_orgid bigint, IN p_empid character varying, IN p_subclientid character varying, IN p_empclientid character varying, IN p_processheadid character varying, IN p_fleetcoordinatorid character varying, IN p_assigned_date character varying, IN p_statuscode character varying, IN p_statussubcode character varying, IN p_statusstartdate character varying, IN p_statusenddate character varying, IN p_subcodereason character varying, IN p_statusremarks character varying, IN p_lastlivedate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE 
	V_OrgID 				BIGINT;
 	V_ESH_ID 				INT;
 	V_EC_UUID 				VARCHAR(50);
 	V_ES_UUID 				VARCHAR(50);
 	V_StatusCode 			VARCHAR(50);
 	V_StatusSubCode 		VARCHAR(50);
 	V_StartDate 			VARCHAR(50);
 	V_EndDate 				VARCHAR(50);
 	V_LastLiveDate 			VARCHAR(50);
 	V_SubCodeReason 		VARCHAR(300);
 	V_StatusRemarks 		VARCHAR(300);
 	V_PrimaryClient_UUID 	VARCHAR(50);
 	V_SubClientID 			VARCHAR(50);
 	V_Project_Live_Date 	VARCHAR(50);
    V_ClientFlag 			SMALLINT DEFAULT 0;
    V_StatusFlag 			SMALLINT DEFAULT 0;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN	
				IF EXISTS(SELECT 'X' FROM Employee WHERE EmpID = P_EmpID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
				BEGIN
					SELECT Client_UUID INTO V_SubClientID FROM Employee 
                    WHERE OrgID = P_OrgID  AND EmpID = P_EmpID AND RowStatus = 'A' LIMIT 1;
                    
					IF NOT EXISTS(SELECT 'X' FROM AssetDetails WHERE OrgID = P_OrgID AND RowStatus = 'A' 
													AND EmpID = P_EmpID AND P_StatusCode = 'LEFT' LIMIT 1) THEN
					BEGIN
						IF NOT EXISTS(SELECT 'X' FROM SimDetails WHERE OrgID = P_OrgID AND RowStatus = 'A' 
														AND EmpID = P_EmpID AND P_StatusCode = 'LEFT' LIMIT 1) THEN
						BEGIN
							START TRANSACTION;
							
                            
							IF (COALESCE(P_SubClientID, '') <> '') THEN
							BEGIN
								IF(V_SubClientID = P_SubClientID) THEN
								BEGIN
									IF (P_StatusCode <> 'PIPELINE') THEN
									BEGIN
										IF (COALESCE(P_ProcessHeadID, '') <> '') THEN
										BEGIN
											IF EXISTS(SELECT 'X' FROM ProcessHead WHERE OrgID = P_OrgID AND Client_UUID = P_SubClientID
																				AND ProcessHead_UUID = COALESCE(P_ProcessHeadID, '') LIMIT 1) THEN
											BEGIN	
												IF (COALESCE(P_FleetCoordinatorID, '') <> '')
													AND NOT EXISTS (SELECT 'X' FROM FleetCoordinatorDetails WHERE OrgID = P_OrgID
														AND ProcessHead_UUID = P_ProcessHeadID AND FC_UUID = P_FleetCoordinatorID LIMIT 1) THEN
												BEGIN
													SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 101;
												END;
												ELSE 
												BEGIN
													V_ClientFlag := 1;
												END;
												END IF;
											END;
											ELSE
											BEGIN
												SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
											END;
											END IF;
										END;
										ELSE 
										BEGIN
											V_ClientFlag := 1; 
										END;
										END IF;
		
										
										IF (V_ClientFlag = 1) THEN
										BEGIN
											SELECT PrimaryClient_UUID INTO V_PrimaryClient_UUID FROM ClientDetail WHERE OrgID = P_OrgID LIMIT 1;
											
--											SQL_SAFE_UPDATES := 0;
											UPDATE Employee
											SET
											EmpClientID			= P_EmpClientID, 
											ProcessHeadID 		= P_ProcessHeadID, 
											FleetCoordinatorID 	= CASE WHEN P_ProcessHeadID IS NOT NULL THEN P_FleetCoordinatorID ELSE NULL END,
											ProjectLiveDate		= P_Assigned_Date,
											StatusCode			= P_StatusCode,
											StatusSubCode		= CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusSubCode ELSE NULL END, 
											StatusRemarks		= CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusRemarks ELSE NULL END
											WHERE EmpID = P_EmpID AND OrgID = P_OrgID;
												
											UPDATE AssetDetails
											SET
											StatusCode 		= CASE WHEN P_StatusCode = 'LIVE' THEN 'UTILIZED' ELSE 'NON_UTILIZED' END,
											StatusSubCode 	= NULL,
											LastUpdated		= NOW(),
											UpdatedBy		= P_LoginID
											WHERE OrgID = P_OrgID AND EmpID = P_EmpID;
											
											V_EC_UUID := UPPER(REPLACE(UUID(), '-', ''));
			
											INSERT INTO EmployeeClientDetails(EC_UUID, EmpID, PrimaryClient_UUID, Client_UUID, EmpClientID, 
											AssignDate, OrgID, CreatedBy)
											VALUES
											(V_EC_UUID, P_EmpID, V_PrimaryClient_UUID, P_SubClientID, P_EmpClientID, P_Assigned_Date, P_OrgID, P_LoginID);
									
											V_StatusFlag := 1;
										END;
										END IF;
									END;
									ELSE 
									BEGIN
										SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 124;
									END;
									END IF;
								END;
								ELSE 
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 88;
								END;
								END IF;
							END;
							
                            
							ELSE 
							BEGIN
								IF ((COALESCE(V_SubClientID, '') <> '' AND P_StatusCode <> 'PIPELINE') OR (COALESCE(V_SubClientID, '') = '' AND P_StatusCode <> 'LIVE')) THEN
								BEGIN
--									SQL_SAFE_UPDATES := 0;
--									UPDATE Employee
--									SET
--									StatusCode		= P_StatusCode,
--									StatusSubCode	= CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusSubCode ELSE NULL END, 
--									StatusRemarks	= CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusRemarks ELSE NULL END
--									WHERE EmpID = P_EmpID AND RowStatus = 'A' ORDER BY Created DESC LIMIT 1;

									UPDATE Employee
									SET
									    StatusCode = P_StatusCode,
									    StatusSubCode = CASE 
									                        WHEN P_StatusCode <> 'LIVE' 
									                        THEN P_StatusSubCode 
									                        ELSE NULL 
									                    END,
									    StatusRemarks = CASE 
									                        WHEN P_StatusCode <> 'LIVE' 
									                        THEN P_StatusRemarks 
									                        ELSE NULL 
									                    END
									WHERE ctid IN (
									    SELECT ctid
									    FROM Employee
									    WHERE EmpID = P_EmpID
									    AND RowStatus = 'A'
									    ORDER BY Created DESC
									    LIMIT 1
									);
									
									UPDATE AssetDetails
									SET
									StatusCode 		= CASE WHEN P_StatusCode = 'LIVE' THEN 'UTILIZED' ELSE 'NON_UTILIZED' END,
									StatusSubCode 	= NULL,
									LastUpdated		= NOW(3),
									UpdatedBy		= P_LoginID
									WHERE OrgID = P_OrgID AND EmpID = P_EmpID;
									
									V_StatusFlag := 2;
								END;
								ELSE
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 125;
								END;
								END IF; 
							END;
							END IF;
							
							IF (V_StatusFlag = 1 OR V_StatusFlag = 2) THEN
							BEGIN
								V_ES_UUID := UPPER(REPLACE(UUID(), '-', ''));
						
								SELECT StatusCode, StatusSubCode, StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks
								INTO V_StatusCode, V_StatusSubCode, V_StartDate, V_EndDate, V_LastLiveDate, V_SubCodeReason, V_StatusRemarks
								FROM EmployeeStatus_Logs WHERE EmpID = P_EmpID AND RowStatus = 'A' ORDER BY Created DESC LIMIT 1;
								
								IF NOT EXISTS(SELECT 'X' FROM EmployeeStatus_Logs WHERE EmpID = P_EmpID AND RowStatus = 'A' AND OrgID = P_OrgID LIMIT 1) THEN
								BEGIN
									V_ES_UUID := UPPER(REPLACE(UUID(), '-', ''));
								
									INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, 
									StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
									VALUES
									(V_ES_UUID, P_EmpID, P_StatusCode, 
									CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusSubCode ELSE NULL END, P_StatusStartDate,
									CASE WHEN P_StatusCode = 'NOT_LIVE' AND P_StatusSubCode = 'VACATION' THEN P_StatusEndDate ELSE NULL END,
									P_LastLiveDate, CASE WHEN P_StatusSubCode = 'OTHERS' THEN P_SubCodeReason ELSE NULL END, 
									CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusRemarks ELSE NULL END, P_OrgID, P_LoginID);
		
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 110;
								END;
								ELSE IF ((COALESCE(V_StatusCode, '') <> P_StatusCode) OR (COALESCE(V_StatusSubCode, '') <> P_StatusSubCode) 
										OR (COALESCE(V_StartDate, '') <> P_StatusStartDate) OR (COALESCE(V_EndDate, '') <> P_StatusEndDate)
										OR (COALESCE(V_LastLiveDate, '') <> P_LastLiveDate) OR (COALESCE(V_LastLiveDate, '') <> P_SubCodeReason) 
										OR (COALESCE(V_StatusRemarks, '') <> P_StatusRemarks)) THEN
								BEGIN
									V_ES_UUID := UPPER(REPLACE(UUID(), '-', ''));
								
									INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, 
									StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
									VALUES
									(V_ES_UUID, P_EmpID, P_StatusCode, 
									CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusSubCode ELSE NULL END, P_StatusStartDate,
									CASE WHEN P_StatusCode = 'NOT_LIVE' AND P_StatusSubCode = 'VACATION' THEN P_StatusEndDate ELSE NULL END,
									P_LastLiveDate, CASE WHEN P_StatusSubCode = 'OTHERS' THEN P_SubCodeReason ELSE NULL END, 
									CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusRemarks ELSE NULL END, P_OrgID, P_LoginID);           
								
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 110;       
								END;
								ELSE IF (V_StatusFlag = 2) THEN
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 111;       
								END;
								ELSE 
									SELECT sts, CASE WHEN COALESCE(V_SubClientID, '') <> '' THEN 'Client Updated SuccesfuLly' ELSE msg END msg FROM StatusMessage as s WHERE sm_ID = 102;
								BEGIN
								END;
								END IF;
								END IF;   
								END IF;   
							END;
							END IF;
--							COMMIT;
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 152;
						END;
						END IF;
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 151;
					END;
					END IF;
				
				END;
                ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 34;
                END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_EmployeeStatus_Details', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_fleetcoordinatordetails(IN p_loginid character varying, IN p_orgid bigint, IN p_fleetcoordinator_name character varying, IN p_processhead_id character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE 
	V_OrgID 		BIGINT;
 	V_FC_UUID 		VARCHAR(50);
    V_OrgCode		VARCHAR(50);
    V_SubClientID	VARCHAR(50);
    V_FC_Name		VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	

	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN  
				IF EXISTS(SELECT 'X' FROM ProcessHead WHERE ProcessHead_UUID = P_ProcessHead_ID AND OrgID = P_OrgID LIMIT 1) THEN
				BEGIN
					SELECT Client_UUID INTO V_SubClientID FROM ProcessHead WHERE ProcessHead_UUID = P_ProcessHead_ID AND OrgID = P_OrgID;

					SELECT FC_Name INTO V_FC_Name FROM FleetCoordinatorDetails
					WHERE OrgID = P_OrgID AND FC_Name = P_FleetCoordinator_Name 
                    AND ProcessHead_UUID IN (SELECT ProcessHead_UUID FROM ProcessHead WHERE Client_UUID = V_SubClientID);

					IF (COALESCE(V_FC_Name, '') = '') THEN
                    BEGIN
						V_FC_UUID := UPPER(REPLACE(UUID(), '-', ''));
		
						INSERT INTO FleetCoordinatorDetails(FC_UUID, FC_Name, ProcessHead_UUID, Created, CreatedBy, OrgID)
						VALUES
						(V_FC_UUID, P_FleetCoordinator_Name, P_ProcessHead_ID, NOW(3), P_LoginID, P_OrgID);
					
						SELECT s.sts, s.msg INTO sts, msg, V_FC_UUID AS fleetcoordinator_id FROM StatusMessage as s WHERE sm_ID = 100;
					END;
                    ELSE 
                    BEGIN  
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 99;
                    END;
					END IF;
				END;
				ELSE 
				BEGIN 
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 64;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_FleetCoordinatorDetails', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
  					

  
					
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_lookuptype_sponsor(IN p_loginid character varying, IN p_orgid bigint, IN p_valuedescr character varying, IN p_namedescr character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	 DECLARE 
	V_OrgID		BIGINT;
     V_TypeValue 	INT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
        
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN 
				IF NOT EXISTS(SELECT 'X' FROM LookupType WHERE TypeName = 'SPNSR' AND NameDescr = P_NameDescr) THEN
				BEGIN
					INSERT INTO LookupType(TypeName, ValueDescr, TypeValue, NameDescr, RowStatus)
					SELECT 'SPNSR', UPPER(REGEXP_REPLACE(P_ValueDescr, '[^a-zA-Z0-9]', '_')), COALESCE(MAX(TypeValue), 0) + 1, P_NameDescr, 'A'
					FROM LookupType 
                    WHERE TypeName = 'SPNSR';
									
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 1;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 127;
				END;
				END IF;
				END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_LookupType_Sponsor', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
        

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_orgdetail(IN p_orgid bigint, IN p_orgname character varying, IN p_address1 character varying, IN p_address2 character varying, IN p_zipcode character varying, IN p_officecontactnumber character varying, IN p_officeemailid character varying, IN p_isdcode smallint, IN p_createdby character varying, IN p_orgcode character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$
 
	DECLARE 
	V_RoleID	VARCHAR(50);
    V_OrgID		BIGINT;
    V_OrgCode	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;
BEGIN
    
    
    
    
	IF(COALESCE(P_OrgID, -1) = -1) THEN
	BEGIN  
    

		IF NOT EXISTS(SELECT 'X' FROM OrgDetail WHERE OfficeEmailID = P_OfficeEmailID LIMIT 1) THEN
		BEGIN  
			IF NOT EXISTS(SELECT 'X' FROM OrgDetail WHERE OfficeContactNumber = P_OfficeContactNumber LIMIT 1) THEN
			BEGIN  
				IF NOT EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgCode = P_OrgCode LIMIT 1) THEN
				BEGIN
					V_RoleID := UPPER(REPLACE(UUID(), '-', ''));
					
					INSERT INTO OrgDetail(OrgName, OrgCode, Address1, Address2, ZipCode, OfficeContactNumber, 
					OfficeEmailID, RoleID, ISDCode, CreatedBy) 
					VALUES(P_OrgName, P_OrgCode, P_Address1, P_Address2, P_ZipCode, P_OfficeContactNumber, 
					P_OfficeEmailID, V_RoleID, P_ISDCode, P_CreatedBy);  
					
					V_OrgID := LAST_INSERT_ID();
					
					INSERT INTO Roles(RoleID, RoleName, DefaultFeatureID, OrgID, CreatedBy, UserType) 
					VALUES(V_RoleID, CONCAT('R-', LOWER(REPLACE(P_OrgName, ' ', ''))), '', V_OrgID, P_CreatedBy, 2);
	
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 1; 
					
					OPEN cur2 FOR SELECT V_RoleID AS roleid, V_OrgID AS orgid, P_OrgCode AS orgcode;
                END;  
				ELSE  
				BEGIN  
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 51;
				END;  
				END IF;
            END;  
			ELSE  
			BEGIN  
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 18;
			END;  
			END IF;
		END;  
		ELSE  
		BEGIN  
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 17;
		END;  
		END IF;
	END;
	ELSE
	BEGIN    
		IF EXISTS (SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
        BEGIN
			IF NOT EXISTS (SELECT 'X' FROM OrgDetail WHERE OfficeEmailID = P_OfficeEmailID AND OrgID <> P_OrgID LIMIT 1) THEN
			BEGIN
				IF NOT EXISTS (SELECT 'X' FROM OrgDetail WHERE OfficeContactNumber = P_OfficeContactNumber AND OrgID <> P_OrgID LIMIT 1) THEN
				BEGIN
					SELECT JSON_AGG(JSON_BUILD_OBJECT("OrgID", OrgID, "OrgName", OrgName, "Address1", Address1,
					"Address2", Address2, "ZipCode", ZipCode, "OfficeContactNumber", OfficeContactNumber, 
					"OfficeEmailID", OfficeEmailID, "ISDCode", ISDCode, "LogoPath", LogoPath)) AS orgdetails
                    FROM OrgDetail
                    WHERE OrgID = P_OrgID;  
                    
--					SQL_SAFE_UPDATES := 0;
					UPDATE OrgDetail 
					SET OrgName 				= P_OrgName, 			
						Address1 				= P_Address1,	
						Address2 				= P_Address2,
						ZipCode 				= P_ZipCode, 				
						OfficeContactNumber 	= P_OfficeContactNumber, 	
						OfficeEmailID 			= P_OfficeEmailID, 		
						ISDCode 				= P_ISDCode				
					WHERE OrgID 				= P_OrgID;  
				
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;
					
					OPEN cur2 FOR SELECT RoleID AS roleid, OrgID AS orgid, OrgCode AS orgcode FROM OrgDetail WHERE OrgID = P_OrgID;
                    

				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 18;
				END;
				END IF;
			END;
			ELSE
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 17;
			END;
			END IF;
		END;
		ELSE
		BEGIN
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 20;
		END;
		END IF;
	END;
    END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_OrgDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_orgdetail_core(IN p_orgid bigint, IN p_orgname character varying, IN p_address1 character varying, IN p_address2 character varying, IN p_zipcode character varying, IN p_officecontactnumber character varying, IN p_officeemailid character varying, IN p_isdcode smallint, IN p_createdby character varying, IN p_orgcode character varying, IN p_country character varying, IN p_currency character varying, IN p_language character varying, IN p_website character varying, IN p_gst_vat character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$
 
	DECLARE 
	V_RoleID	VARCHAR(50);
    V_OrgID		BIGINT;
    V_OrgCode	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
    
    
	IF(COALESCE(P_OrgID, -1) = -1) THEN
	BEGIN  
    

		IF NOT EXISTS(SELECT 'X' FROM OrgDetail WHERE OfficeEmailID = P_OfficeEmailID LIMIT 1) THEN
		BEGIN  
			IF NOT EXISTS(SELECT 'X' FROM OrgDetail WHERE OfficeContactNumber = P_OfficeContactNumber LIMIT 1) THEN
			BEGIN  
				IF NOT EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgCode = P_OrgCode LIMIT 1) THEN
				BEGIN
					V_RoleID := UPPER(REPLACE(UUID(), '-', ''));
					
					INSERT INTO OrgDetail(OrgName, OrgCode, Address1, Address2, ZipCode, 
                    OfficeContactNumber, 
					OfficeEmailID, RoleID, ISDCode, CreatedBy) 
					VALUES(P_OrgName, P_OrgCode, P_Address1, P_Address2, P_ZipCode,
                    P_OfficeContactNumber, 
					P_OfficeEmailID, V_RoleID, P_ISDCode, P_CreatedBy);  
					
					V_OrgID := LAST_INSERT_ID();
					
					INSERT INTO Roles(RoleID, RoleName, DefaultFeatureID, OrgID, CreatedBy, UserType) 
					VALUES(V_RoleID, CONCAT('R-', LOWER(REPLACE(P_OrgName, ' ', ''))), '', 
                    V_OrgID, P_CreatedBy, 2);
	
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 1; 
					
					OPEN cur2 FOR SELECT V_RoleID AS roleid, V_OrgID AS orgid, P_OrgCode AS orgcode;
                END;  
				ELSE  
				BEGIN  
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 51;
				END;  
				END IF;
            END;  
			ELSE  
			BEGIN  
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 18;
			END;  
			END IF;
		END;  
		ELSE  
		BEGIN  
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 17;
		END;  
		END IF;
	END;
	ELSE
	BEGIN    
		IF EXISTS (SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
        BEGIN
			IF NOT EXISTS (SELECT 'X' FROM OrgDetail WHERE OfficeEmailID = P_OfficeEmailID AND OrgID <> P_OrgID LIMIT 1) THEN
			BEGIN
				IF NOT EXISTS (SELECT 'X' FROM OrgDetail WHERE OfficeContactNumber = P_OfficeContactNumber AND OrgID <> P_OrgID LIMIT 1) THEN
				BEGIN
                
                    
--                    SQL_SAFE_UPDATES := 0;
                    UPDATE OrgDetail 
                    SET OrgName              = P_OrgName, 			
                        Address1             = P_Address1,	
                        Address2             = P_Address2,
                        ZipCode              = P_ZipCode, 				
                        OfficeContactNumber  = P_OfficeContactNumber, 	
                        OfficeEmailID        = P_OfficeEmailID, 		
                        ISDCode              = P_ISDCode,
                        Country              = P_Country,
                        Currency             = P_Currency,
                        Language             = P_Language,
                        Website              = P_Website,
                        GST_VAT              = P_GST_VAT
                    WHERE OrgID              = P_OrgID;  
				
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;
					
					OPEN cur2 FOR SELECT RoleID AS roleid, OrgID AS orgid, OrgCode AS 
                    orgcode FROM OrgDetail WHERE OrgID = P_OrgID;
                    

				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 18;
				END;
				END IF;
			END;
			ELSE
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 17;
			END;
			END IF;
		END;
		ELSE
		BEGIN
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 20;
		END;
		END IF;
	END;
    END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_OrgDetail_Core', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_orgdetail_logo_core(IN p_loginid character varying, IN p_orgid bigint, IN p_logopath character varying, IN p_previousvalues json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
  
    DECLARE
	V_LogoPath	VARCHAR(300);
	"ErrMsg" text;

BEGIN
    
	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginID AND UserType in(1,2)  LIMIT 1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgID LIMIT 1) THEN
		BEGIN
		 	IF (P_PreviousValues IS NULL) THEN
		 	BEGIN 
				SELECT LogoPath INTO V_LogoPath FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;
				
--				SQL_SAFE_UPDATES := 0;					
				UPDATE OrgDetail
				SET LogoPath = P_LogoPath
				WHERE OrgID = P_OrgID;
					
				SELECT sts, (CASE WHEN COALESCE(V_LogoPath, '') = '' THEN msg ELSE 'Updated Successfully' END) AS msg
				FROM StatusMessage as s WHERE sm_Id = 1;
			END;
			ELSE 
			BEGIN
--				DROP  TABLE IF EXISTS TempOrgOldValues;
--				CREATE TEMP TABLE TempOrgOldValues
--				OPEN cur2 FOR SELECT OrgID, OrgName, Address1, Address2, ZipCode, OfficeContactNumber, 
--                OfficeEmailID, ISDCode, LogoPath FROM LATERAL
--				( SELECT
--										(json_data->>')::VARCHAR(50) AS OrgID,
--					 				(json_data->>')::VARCHAR(150) AS OrgName,
--									(json_data->>')::VARCHAR(300) AS Address1,
--									(json_data->>')::VARCHAR(300) AS Address2,
--					 				(json_data->>')::VARCHAR(50) AS ZipCode,
--					 	(json_data->>')::VARCHAR(100) AS OfficeContactNumber,
-- 					 			(json_data->>')::VARCHAR(100) AS OfficeEmailID,
--					 				(json_data->>')::SMALLINT AS ISDCode,
--					 				(json_data->>')::VARCHAR(300) AS LogoPath 
--				FROM (SELECT JSONB_PATH_QUERY(P_PreviousValues::JSONB, "$[*]") json_data) t) AS JT1;
--                
--				SQL_SAFE_UPDATES := 0;	
				
				DROP TABLE IF EXISTS TempOrgOldValues;

				CREATE TEMP TABLE TempOrgOldValues AS
				SELECT *
				FROM jsonb_to_recordset(P_PreviousValues::jsonb) AS JT1(
				    OrgID VARCHAR(50),
				    OrgName VARCHAR(150),
				    Address1 VARCHAR(300),
				    Address2 VARCHAR(300),
				    ZipCode VARCHAR(50),
				    OfficeContactNumber VARCHAR(100),
				    OfficeEmailID VARCHAR(100),
				    ISDCode SMALLINT,
				    LogoPath VARCHAR(300)
				);

		
				UPDATE OrgDetail O  
				SET 
                OrgName 				= JT.OrgName, 				
                Address1				= JT.Address1,			
                Address2				= JT.Address2,
                ZipCode 				= JT.ZipCode,
                OfficeContactNumber 	= JT.OfficeContactNumber,
				OfficeEmailID 		= JT.OfficeEmailID,
                ISDCode 				= JT.ISDCode,
                LogoPath 				= JT.LogoPath
				FROM TempOrgOldValues JT WHERE O.OrgID = JT.OrgID
				AND O.OrgID = P_OrgID;   
--          
 				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 2;
                
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;
    
    
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_agencydetails(IN p_loginid character varying, IN p_orgid bigint, IN p_agencyname character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE 
	V_OrgID 			BIGINT;
	V_Agency_UUID 		VARCHAR(50);
    V_OrgCode			VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;
	

BEGIN

	

	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN  
				SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;
                
				IF NOT EXISTS(SELECT 'X' FROM Pre_AgencyDetails WHERE AgencyName = P_AgencyName AND OrgID = P_OrgID LIMIT 1) THEN
				BEGIN  
					V_Agency_UUID := UPPER(REPLACE(UUID(), '-', ''));
	
					INSERT INTO Pre_AgencyDetails(Agency_UUID, AgencyName, Created, CreatedBy, OrgID)
					VALUES
					(V_Agency_UUID, P_AgencyName, NOW(3), P_LoginID, P_OrgID);
				
					SELECT sts, 'Congratulations...! Agency details added sucessfully' AS msg, V_Agency_UUID AS agencyid FROM StatusMessage as s WHERE sm_ID = 1;
                   END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 61;
                END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_AgencyDetails', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
					
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_arrivaldate(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_arrivaldate date, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 			BIGINT;
 	V_PVD_ID 			INT;
    V_SessionID			VARCHAR(50);
    V_SponsorType		VARCHAR(50);
    V_Category			VARCHAR(50);
    V_ChangeStsPath		VARCHAR(300);
    V_EVisaPath			VARCHAR(300);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID, PVD_ID, SponsorType, Category, EVisaPath, ChangeStsPath 
                INTO V_SessionID, V_PVD_ID, V_SponsorType, V_Category, V_EVisaPath, V_ChangeStsPath 
                FROM Pre_VisaDetails 
                WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                IF(COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF((V_SponsorType IN ('ALIGN', 'SYNERGY'))) THEN				
					BEGIN
						IF(COALESCE(V_EVisaPath, '') <> '') THEN
						BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_VisaDetails
							SET 
							ArrivalDate		= P_ArrivalDate, 
							Stage_UUID		= '4217D39E8EDA11F0AF81000C2971ED6B',
							CurrentStage	= 8,
                            Updated			= NOW(),
							UpdatedBy		= P_LoginID
							WHERE ProcessID = (SELECT ProcessID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID LIMIT 1);
							
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_VisaDetails_Duration
							SET 
							EndTime 		= 	NOW(),
							Updated			= 	NOW(),
							UpdatedBy		= 	P_LoginID
							WHERE StageValue = 8 AND ProcessID = P_ProcessID;
								
							IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 9 AND ProcessID = P_ProcessID LIMIT 1) THEN
							BEGIN
								INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
								VALUES
								(P_ProcessID, 9, NOW(3), 'B63A98CB202211F08A98000C2971ED6B', '8EE4247728E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
							END;					
							END IF;
									
							SELECT sts, (CASE WHEN V_ChangeStsPath IS NULL THEN 'Arrival Date saved sucessfully' 
							ELSE CONCAT('Arrival Date ', LOWER(msg)) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid 
							FROM StatusMessage as s WHERE sm_ID = 2;
--							COMMIT;
						
						END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
                    END;
                    ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 136;
					END;
					END IF;
                END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;
    
	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_ArrivalDate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
                            


                
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_changestatus(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_changestspath character varying, IN p_changests_issuedate character varying, IN p_changests_approvaldate character varying, IN p_changests_expirydate character varying, IN p_changests_rawdata text, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 			BIGINT;
 	V_PVD_ID 			INT;
    V_SessionID			VARCHAR(50);
    V_SponsorType		VARCHAR(50);
    V_Category			VARCHAR(50);
    V_ChangeStsPath		VARCHAR(300);
    V_EVisaPath			VARCHAR(300);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    

    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID, PVD_ID, SponsorType, Category, EVisaPath, ChangeStsPath 
                INTO V_SessionID, V_PVD_ID, V_SponsorType, V_Category, V_EVisaPath, V_ChangeStsPath 
                FROM Pre_VisaDetails 
                WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                IF(COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF(V_Category <> 'OUTSIDE') THEN
					BEGIN
						IF(COALESCE(V_EVisaPath, '') <> '') THEN
						BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_VisaDetails
							SET 
							ChangeStsPath			=	P_ChangeStsPath, 
							ChangeSts_IssueDate 	=	P_ChangeSts_IssueDate,
							ChangeSts_ApprovalDate	= 	P_ChangeSts_ApprovalDate,
							ChangeSts_ExpiryDate	= 	P_ChangeSts_ExpiryDate,
							ChangeSts_RawData	 	=	P_ChangeSts_RawData,
							Stage_UUID				=	'8EE423C328E311F0AFA9000C2971ED6B',
							CurrentStage			=	7,
                            Updated					=	NOW(),
							UpdatedBy				=	P_LoginID
							WHERE ProcessID = (SELECT ProcessID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID LIMIT 1);
							
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_VisaDetails_Duration
							SET 
							EndTime 		= 	NOW(),
							Updated			= 	NOW(),
							UpdatedBy		= 	P_LoginID
							WHERE StageValue = 7 AND ProcessID = P_ProcessID;
								
							IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 8 AND ProcessID = P_ProcessID LIMIT 1) THEN
							BEGIN
							
                            
								INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
								VALUES
								(P_ProcessID, CASE WHEN V_SponsorType IN ('ALIGN', 'SYNERGY') THEN 8 ELSE 9 END, NOW(3), 'B63A98CB202211F08A98000C2971ED6B', 
                                CASE WHEN V_SponsorType IN ('ALIGN', 'SYNERGY') THEN '4217D39E8EDA11F0AF81000C2971ED6B' ELSE '8EE4247728E311F0AFA9000C2971ED6B' END, 
                                P_OrgID, P_LoginID, NOW(3), 'A');
							END;
							END IF;
									
							SELECT sts, (CASE WHEN V_ChangeStsPath IS NULL THEN 'Change Status saved sucessfully' 
							ELSE CONCAT('Change Status ', LOWER(msg)) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid 
							FROM StatusMessage as s WHERE sm_ID = 2;
--							COMMIT;
						
						END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
                    END;
                    ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 120;
					END;
					END IF;
                END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_ChangeStatus', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
                
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_designationdetails(IN p_loginid character varying, IN p_orgid bigint, IN p_designationname character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
   
	DECLARE 
	V_OrgID 				BIGINT;
 	V_Designation_UUID 		VARCHAR(50);
    V_OrgCode				VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

	

	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN  
				SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;
					
                    IF NOT EXISTS(SELECT 'X' FROM Pre_DesignationDetails WHERE DesignationName = P_DesignationName AND OrgID = P_OrgID LIMIT 1) THEN
					BEGIN  
						V_Designation_UUID := UPPER(REPLACE(UUID(), '-', ''));
	
						INSERT INTO Pre_DesignationDetails(Designation_UUID, DesignationName, Created, CreatedBy, OrgID)
						VALUES
						(V_Designation_UUID, P_DesignationName, NOW(3), P_LoginID, P_OrgID);
				
						SELECT sts, 'Congratulations...! Profession added sucessfully' AS msg, 
                        V_Designation_UUID AS Designationid FROM StatusMessage as s WHERE sm_ID = 1;
                    END;
					
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 63;
                END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DesignationDetails', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
					
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_eco_filedate(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_dlstatus character varying, IN p_institutetype character varying, IN p_primaryclient_uuid character varying, IN p_client_uuid character varying, IN p_eco_fileopendate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 		BIGINT;
	V_PDL_ID 				INT;
 	V_IsDLSkip 				INT;
    V_Ageing 				INT;
    V_SponsorType 			INT;
    V_SessionID				VARCHAR(50);
    V_Process_UUID			VARCHAR(50);
    V_OEIDNo				VARCHAR(50);
 	V_Dept_UUID				VARCHAR(50);
    V_ECO_FileOpenDate		VARCHAR(50);
    V_DLStatus				VARCHAR(50);
    V_LeftStageID			VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID, Process_UUID, OEIDNo, IsDLSkip 
                INTO V_SessionID, V_Process_UUID, V_OEIDNo, V_IsDLSkip
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
                SELECT (CASE WHEN SponsorType = 'FREELANCE_VISA' THEN 1 ELSE 0 END)  
                INTO V_SponsorType
				FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT ECO_FileOpenDate, LeftStageID INTO V_ECO_FileOpenDate, V_LeftStageID
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
				IF(P_DLStatus = 'ISSUE_NEW_DRIVING_LICENSE') THEN
				BEGIN
					IF(P_InstituteType = 'ECO_DRIVE_DUBAI') THEN
					BEGIN
						IF (COALESCE(V_LeftStageID, '') = '') THEN
						BEGIN
							IF NOT EXISTS(SELECT 'X' FROM Pre_DrivingLicense_History WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID 
											AND Stage_UUID = '8D850DAF56FC11F09DB4000C2971ED6B' AND RejectedStage = 3 ORDER BY Created DESC LIMIT 1) THEN	
							BEGIN
								IF NOT EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID 
														AND (EDI_FileOpenDate IS NOT NULL OR FND_EyeTestDate IS NOT NULL) LIMIT 1) THEN
                                BEGIN
									
									IF (COALESCE(V_SessionID, '') <> '') THEN
									BEGIN
										IF ((COALESCE(V_OEIDNo, '') <> '') OR (V_SponsorType = 1)) THEN
										BEGIN
											IF ((COALESCE(V_DLStatus, '') <> 'EXISTING_DRIVING_LICENSE') OR (COALESCE(V_DLStatus, '') <> 'NO_DRIVING_LICENSE')) THEN		
											BEGIN
												START TRANSACTION;
												IF NOT EXISTS (SELECT 'X' FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID LIMIT 1) THEN
												BEGIN
													INSERT INTO Pre_DrivingLicense(Process_UUID, ProcessID, ECO_FileOpenDate, 
													ECO_MaterialReceiveSts, DLStatus, OrgID, CreatedBy, Created, RowStatus, 
													Stage_UUID, CurrentStage, SessionID)
													VALUES
													(V_Process_UUID, P_ProcessID, P_ECO_FileOpenDate, 
													2, 'ISSUE_NEW_DRIVING_LICENSE', P_OrgID, P_LoginID, NOW(), 'A', 
													'8D8501DB56FC11F09DB4000C2971ED6B', 1, V_SessionID);
													
--													SQL_SAFE_UPDATES := 0;
													UPDATE Pre_VisaDetails
													SET 
													PrimaryClient_UUID	= P_PrimaryClient_UUID,
													Client_UUID			= P_Client_UUID
													WHERE ProcessID = P_ProcessID;

													IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID 
																	AND Stage_UUID = '8D8501DB56FC11F09DB4000C2971ED6B' 
																	AND StageValue = 1 AND ProcessID = P_ProcessID LIMIT 1) THEN
													BEGIN
														INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, Dept_UUID, 
														Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
														VALUES
														(P_ProcessID, 1, NOW(), NOW(), V_Dept_UUID, '8D8501DB56FC11F09DB4000C2971ED6B', P_OrgID, P_LoginID, NOW(), 'A'),
														(P_ProcessID, 2, NOW(), NULL, V_Dept_UUID, '8D850C2056FC11F09DB4000C2971ED6B', P_OrgID, P_LoginID, NOW(), 'A');
													END;
													END IF;
												END;
												ELSE
												BEGIN
--													SQL_SAFE_UPDATES := 0;
													UPDATE Pre_DrivingLicense
													SET
													ECO_FileOpenDate 		= P_ECO_FileOpenDate,
													Updated					= NOW(3),
													UpdatedBy				= P_LoginID
													WHERE ProcessID = P_ProcessID;
													
--													SQL_SAFE_UPDATES := 0;
													UPDATE Pre_VisaDetails
													SET 
													PrimaryClient_UUID	= P_PrimaryClient_UUID,
													Client_UUID			= P_Client_UUID
													WHERE ProcessID = P_ProcessID;
												END;
												END IF;
													
												SELECT PDL_ID INTO V_PDL_ID
												FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
												
												SELECT (CASE WHEN Stage_UUID <> '8D85174056FC11F09DB4000C2971ED6B' 
												THEN (DATEDIFF(CURRENT_DATE, DATE(Created)) + 1) ELSE 0 END) INTO V_Ageing 
												FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
									
												SELECT sts, (CASE WHEN P_ECO_FileOpenDate IS NOT NULL THEN "Date captured and status updated as 'File Opening'" 
												ELSE "Date not captured and status not updated as 'File Opening'" END) msg, 
                                                V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid, V_Ageing AS ageing 
                                                FROM StatusMessage as s WHERE sm_ID = 2;
												COMMIT;
											
											END;
											ELSE
											BEGIN
												SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 134;
											END;
											END IF;
										END;
										ELSE
										BEGIN
											SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
										END;
										END IF;
									END;
									ELSE 
									BEGIN
										SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
									END;
									END IF;
								END;
								ELSE 
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 74;
								END;
								END IF;
							END;
							ELSE 
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 119;
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 130;
						END;
						END IF;
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 71;
					END;
					END IF;	
                END;
                ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 135;
				END;
				END IF;	
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_ECO_FileDate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_eco_lecture(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_eco_materialreceivests integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 					BIGINT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_ECO_FileOpenDate			VARCHAR(50);
 	V_PDL_ID 					INT;
 	V_ECO_MaterialReceiveSts	INT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, ECO_FileOpenDate, ECO_MaterialReceiveSts
                INTO V_PDL_ID, V_ECO_FileOpenDate, V_ECO_MaterialReceiveSts
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (COALESCE(V_ECO_FileOpenDate, '') <> '') THEN
						BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							ECO_MaterialReceiveSts	= 	P_ECO_MaterialReceiveSts,
							Updated					= 	NOW(),
							UpdatedBy				= 	P_LoginID
							WHERE ProcessID = P_ProcessID;
							
                            IF(P_ECO_MaterialReceiveSts = 1) THEN
                            BEGIN
								UPDATE Pre_VisaDetails_Duration
								SET 
								EndTime 		= 	NOW(),
								Updated			= 	NOW(),
								UpdatedBy		= 	P_LoginID
								WHERE ProcessID = P_ProcessID AND StageValue = 2 AND
                                Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D850C2056FC11F09DB4000C2971ED6B';
								
								IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 3
													AND Stage_UUID = '8D850DAF56FC11F09DB4000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN 
								BEGIN                   
									UPDATE Pre_DrivingLicense
									SET
									Stage_UUID		= '8D850C2056FC11F09DB4000C2971ED6B',
									CurrentStage	= 2,
									Updated			= NOW(),
									UpdatedBy		= P_LoginID
									WHERE ProcessID = P_ProcessID;
							         
									INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
									VALUES
									(P_ProcessID, 3, NOW(3), V_Dept_UUID, '8D850DAF56FC11F09DB4000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
								END;
								END IF;
							END;
                            END IF;
							
                            SELECT sts, (CASE WHEN P_ECO_MaterialReceiveSts = 1 THEN 'Material received. Lecture stage updated successfully'  
							WHEN P_ECO_MaterialReceiveSts = 2 THEN 'Material not received. Lecture stage updated accordingly' END) AS msg, 
                            V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid 
                            FROM StatusMessage as s WHERE sm_ID = 2;							
--							COMMIT;
						
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_ECO_Lecture', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
            
            

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_eco_originalreceived(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_eco_odlreceivepath character varying, IN p_eco_odl_number character varying, IN p_eco_odl_issuedate character varying, IN p_eco_odl_expirydate character varying, IN p_eco_odltrafficcode character varying, IN p_eco_odl_rawdata text, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 						BIGINT;
    V_ECO_RoadFinalTestStatus		INT;
 	V_PDL_ID 						INT;
    V_SessionID						VARCHAR(50);
 	V_Dept_UUID						VARCHAR(50);
    V_ECO_ODL_Number				VARCHAR(50);
    V_RejectedCount					VARCHAR(50);
    V_EmpID							VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, ECO_RoadFinalTestStatus, ECO_ODL_Number
                INTO V_PDL_ID, V_ECO_RoadFinalTestStatus, V_ECO_ODL_Number
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF (V_ECO_RoadFinalTestStatus = 1) THEN
					BEGIN
						SELECT EmpID INTO V_EmpID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
						
						IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE ECO_ODL_Number = P_ECO_ODL_Number
										AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE ECO_ODL_Number = P_ECO_ODL_Number AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'Driving License Number already exists' AS msg;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This Driving License Number already assigned to another Process' AS msg;									
							END;
							END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_ECO_ODL_Number
										AND EmpID <> COALESCE(V_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_ECO_ODL_Number AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'Driving License Number already exists in Employee Master' AS msg;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This Driving License Number already assigned to another Employee in Employee Master' AS msg;									
							END;
							END IF;
						END;
                        ELSE 
                        BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							ECO_ODLReceivePath 		= P_ECO_ODLReceivePath,
							ECO_ODL_Number 			= P_ECO_ODL_Number,
							ECO_ODL_IssueDate 		= P_ECO_ODL_IssueDate,
							ECO_ODL_ExpiryDate		= P_ECO_ODL_ExpiryDate,
							ECO_ODLTrafficCode		= P_ECO_ODLTrafficCode,
							ECO_ODL_RawData 		= P_ECO_ODL_RawData,
							Stage_UUID				= '8D85174056FC11F09DB4000C2971ED6B',
							CurrentStage			= 8,
							Updated					= NOW(),
							UpdatedBy				= P_LoginID
							WHERE ProcessID = P_ProcessID;
							
							IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 8 
											AND Stage_UUID = '8D85174056FC11F09DB4000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
							BEGIN	
								INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
								VALUES
								(P_ProcessID, 8, NOW(), NOW(), V_Dept_UUID, '8D85174056FC11F09DB4000C2971ED6B', P_OrgID, P_LoginID, NOW(), 'A');
							END;
							ELSE
							BEGIN
								UPDATE Pre_VisaDetails_Duration
								SET 
								EndTime 			= 	NOW(),
								Updated				= 	NOW(),
								UpdatedBy			= 	P_LoginID
								WHERE ProcessID = P_ProcessID AND StageValue = 8 
                                AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D85174056FC11F09DB4000C2971ED6B';
							END;
							END IF;
							
							SELECT sts, (CASE WHEN P_ECO_ODL_Number IS NOT NULL THEN 'Original DL received and status updated successfully'  
							ELSE 'Original DL not received and status updated successfully' END) msg, V_PDL_ID AS pdl_autoincr,
							P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						END;
                        END IF;
                        END IF;
					
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_ECO_OriginalReceived', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
  
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_eco_rta_assessmenttest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_eco_roadassesstestdate character varying, IN p_eco_roadassessteststatus integer, IN p_eco_roadassessreattemptdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 						BIGINT;
 	V_Flag 							SMALLINT DEFAULT 0;
 	V_PDL_ID 						INT;
    V_ECO_YardTestStatus			INT;
    V_ECO_RoadAssessTestStatus		INT;
    V_SessionID						VARCHAR(50);
 	V_Dept_UUID						VARCHAR(50);
    V_ECO_RoadAssessTestDate		VARCHAR(50);
    V_RejectedCount					VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, ECO_YardTestStatus, ECO_RoadAssessTestDate, ECO_RoadAssessTestStatus
                INTO V_PDL_ID, V_ECO_YardTestStatus, V_ECO_RoadAssessTestDate, V_ECO_RoadAssessTestStatus
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
				SELECT RejectedCount INTO V_RejectedCount
                FROM Pre_VisaDetails_Duration 
				WHERE ProcessID = P_ProcessID AND StageValue = 6 
                AND Dept_UUID = V_Dept_UUID  AND Stage_UUID = '8D85114456FC11F09DB4000C2971ED6B';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (V_ECO_YardTestStatus = 1) THEN
						BEGIN
						IF (V_ECO_RoadAssessTestStatus = 1) THEN
						BEGIN
							IF (P_ECO_RoadAssessTestStatus = 2) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
							END;
							ELSE 
							BEGIN
								V_Flag := 1; 
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							V_Flag := 1;
						END;
						END IF;
						
						IF (V_Flag = 1) THEN			
                        BEGIN
--								START TRANSACTION;
--								SQL_SAFE_UPDATES := 0;
								UPDATE Pre_DrivingLicense
								SET
								ECO_RoadAssessTestDate		= P_ECO_RoadAssessTestDate,
								ECO_RoadAssessTestStatus	= P_ECO_RoadAssessTestStatus,
								ECO_RoadAssessReAttemptDate	= P_ECO_RoadAssessReAttemptDate,
								Updated						= NOW(3),
								UpdatedBy					= P_LoginID
								WHERE ProcessID = P_ProcessID;
									
								IF (P_ECO_RoadAssessTestStatus = 2) THEN
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									RejectedCount 		= 	RejectedCount + 1,
									LastRejectedTime	= 	NOW(),
									Updated				= 	NOW(),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 6
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D85114456FC11F09DB4000C2971ED6B';
	
									IF (COALESCE(V_ECO_RoadAssessTestDate,'') <> '') THEN
									BEGIN
										INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, ECO_FileOpenDate, ECO_MaterialReceiveSts, 
                                        ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, ECO_TheoryTranslation, 
                                        ECO_SafetyKitIssueSts, ECO_YardTestDate, ECO_YardTestStatus, ECO_YardReAttemptDate, 
                                        ECO_RoadAssessTestDate, ECO_RoadAssessTestStatus, ECO_RoadAssessReAttemptDate, OrgID, CreatedBy, 
                                        Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
										SELECT PDL_ID, Process_UUID, ProcessID, ECO_FileOpenDate, ECO_MaterialReceiveSts, 
                                        ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, ECO_TheoryTranslation, 
                                        ECO_SafetyKitIssueSts, ECO_YardTestDate, ECO_YardTestStatus, ECO_YardReAttemptDate, 
                                        ECO_RoadAssessTestDate, ECO_RoadAssessTestStatus, ECO_RoadAssessReAttemptDate, OrgID, CreatedBy, 
                                        Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 6
										FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
									END;
									END IF;
								END;
								ELSE
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									EndTime 			= 	NOW(),
									Updated				= 	NOW(),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 6
                                    AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D85114456FC11F09DB4000C2971ED6B';
								
									IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 7
													AND Stage_UUID = '8D85136256FC11F09DB4000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
									BEGIN
--										SQL_SAFE_UPDATES := 0;
										UPDATE Pre_DrivingLicense
										SET
										Stage_UUID			= '8D85114456FC11F09DB4000C2971ED6B',
										CurrentStage		= 6,
										Updated				= NOW(3),
										UpdatedBy			= P_LoginID
										WHERE ProcessID = P_ProcessID;
							    
										INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
										VALUES
										(P_ProcessID, 7, NOW(3), V_Dept_UUID, '8D85136256FC11F09DB4000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
									END;
									END IF;
								END;
								END IF;

                                SELECT sts, (CASE WHEN P_ECO_RoadAssessTestStatus = 1 THEN "RTA Road Assessment Test passed.  Status updated as 'RTA Road Assessment'"  
								WHEN P_ECO_RoadAssessTestStatus = 2 THEN "RTA Road Assessment failed.  Status updated as 'RTA Road Assessment'" END) msg, 
                                V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid,
                                CASE WHEN P_ECO_RoadAssessTestStatus = 1 AND P_ECO_RoadAssessReAttemptDate IS NOT NULL THEN P_ECO_RoadAssessReAttemptDate
                                WHEN P_ECO_RoadAssessTestStatus = 1 THEN P_ECO_RoadAssessTestDate ELSE NULL END AS eco_rta_road_assess_test_date 
                                FROM StatusMessage as s WHERE sm_ID = 2;
								COMMIT;
							
						
							END;
							END IF;
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_ECO_RTA_AssessmentTest', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_eco_rta_finaltest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_eco_roadfinaltestdate character varying, IN p_eco_roadfinalteststatus integer, IN p_eco_roadfinalreattemptdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE V_OrgID 						BIGINT;
 	V_Flag 							SMALLINT DEFAULT 0;
 	V_PDL_ID 						INT;
    V_ECO_RoadAssessTestStatus		INT;
    V_ECO_RoadFinalTestStatus		INT;
    V_SessionID						VARCHAR(50);
 	V_Dept_UUID						VARCHAR(50);
    V_ECO_RoadFinalTestDate			VARCHAR(50);
    V_RejectedCount					VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, ECO_RoadAssessTestStatus, ECO_RoadFinalTestDate, ECO_RoadFinalTestStatus
                INTO V_PDL_ID, V_ECO_RoadAssessTestStatus, V_ECO_RoadFinalTestDate, V_ECO_RoadFinalTestStatus
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                                    
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
				SELECT RejectedCount INTO V_RejectedCount
                FROM Pre_VisaDetails_Duration 
                WHERE ProcessID = P_ProcessID AND StageValue = 7
				AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D85136256FC11F09DB4000C2971ED6B';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (V_ECO_RoadAssessTestStatus = 1) THEN
						BEGIN
						IF (V_ECO_RoadFinalTestStatus = 1) THEN
						BEGIN
							IF (P_ECO_RoadFinalTestStatus = 2) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
							END;
							ELSE 
							BEGIN
								V_Flag := 1; 
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							V_Flag := 1;
						END;
						END IF;
						
						IF (V_Flag = 1) THEN			
                        BEGIN
--								START TRANSACTION;
--								SQL_SAFE_UPDATES := 0;
								UPDATE Pre_DrivingLicense
								SET
								ECO_RoadFinalTestDate		= P_ECO_RoadFinalTestDate,
								ECO_RoadFinalTestStatus		= P_ECO_RoadFinalTestStatus,
								ECO_RoadFinalReAttemptDate	= P_ECO_RoadFinalReAttemptDate,
								Updated						= NOW(3),
								UpdatedBy					= P_LoginID
								WHERE ProcessID = P_ProcessID;
								
								IF (P_ECO_RoadFinalTestStatus = 2) THEN
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									RejectedCount 		= 	RejectedCount + 1,
									LastRejectedTime	= 	NOW(3),
									Updated				= 	NOW(3),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 7
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D85136256FC11F09DB4000C2971ED6B';
	
									IF (COALESCE(V_ECO_RoadFinalTestDate,'') <> '') THEN
									BEGIN
										INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, ECO_FileOpenDate, ECO_MaterialReceiveSts, 
                                        ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, ECO_TheoryTranslation, 
                                        ECO_SafetyKitIssueSts, ECO_YardTestDate, ECO_YardTestStatus, ECO_YardReAttemptDate, ECO_RoadAssessTestDate, 
                                        ECO_RoadAssessTestStatus, ECO_RoadAssessReAttemptDate, ECO_RoadFinalTestDate, ECO_RoadFinalTestStatus, 
                                        ECO_RoadFinalReAttemptDate, OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, 
                                        Stage_UUID, CurrentStage, SessionID, RejectedStage)
										SELECT PDL_ID, Process_UUID, ProcessID, ECO_FileOpenDate, ECO_MaterialReceiveSts, 
                                        ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, ECO_TheoryTranslation, 
                                        ECO_SafetyKitIssueSts, ECO_YardTestDate, ECO_YardTestStatus, ECO_YardReAttemptDate, ECO_RoadAssessTestDate, 
                                        ECO_RoadAssessTestStatus, ECO_RoadAssessReAttemptDate, ECO_RoadFinalTestDate, ECO_RoadFinalTestStatus, 
                                        ECO_RoadFinalReAttemptDate, OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, 
                                        Stage_UUID, CurrentStage, SessionID, 7
										FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
									END;
									END IF;
								END;
								ELSE
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									EndTime 			= 	NOW(3),
									Updated				= 	NOW(3),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 7
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D85136256FC11F09DB4000C2971ED6B';
								
									IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 8
													AND Stage_UUID = '8D85174056FC11F09DB4000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
									BEGIN			
--										SQL_SAFE_UPDATES := 0;
										UPDATE Pre_DrivingLicense
										SET
										Stage_UUID		= '8D85136256FC11F09DB4000C2971ED6B',
										CurrentStage	= 7
										WHERE ProcessID = P_ProcessID;
							    						
										INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
										VALUES
										(P_ProcessID, 8, NOW(3), V_Dept_UUID, '8D85174056FC11F09DB4000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
									END;
									END IF;
								END;
								END IF;
                                
                                SELECT sts, (CASE WHEN P_ECO_RoadFinalTestStatus = 1 THEN "RTA Road Final Test passed.  Status updated as 'RTA Road Final Test'"  
								WHEN P_ECO_RoadFinalTestStatus = 2 THEN "RTA Road Final Test failed.  Status updated as 'RTA Road Final Test'" END) msg, 
                                V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid,
                                CASE WHEN P_ECO_RoadFinalTestStatus = 1 AND P_ECO_RoadFinalReAttemptDate IS NOT NULL THEN P_ECO_RoadFinalReAttemptDate
                                WHEN P_ECO_RoadFinalTestStatus = 1 THEN P_ECO_RoadFinalTestDate ELSE NULL END AS eco_rta_road_final_test_date 
                                FROM StatusMessage as s WHERE sm_ID = 2;
								COMMIT;
							
						
							END;
							END IF;
						END;
                        ELSE 
                        BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                        END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_ECO_RTA_FinalTest', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;



END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_eco_rta_theorytest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_eco_theorytestdate character varying, IN p_eco_theoryteststatus integer, IN p_eco_theoryreattemptdate character varying, IN p_eco_theorytranslation character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE
	V_OrgID 					BIGINT;
 	V_Flag 						INT DEFAULT 0;
 	V_PDL_ID 					INT;
    V_ECO_MaterialReceiveSts	INT;
    V_ECO_TheoryTestStatus		INT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_ECO_TheoryTestDate		VARCHAR(50);
    V_ECO_TheoryTranslation		VARCHAR(50);
    V_RejectedCount				VARCHAR(50);
    V_New_RejectedCount			INT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

				SELECT ProcessID, PDL_ID, ECO_MaterialReceiveSts, ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryTranslation
                INTO P_ProcessID, V_PDL_ID, V_ECO_MaterialReceiveSts, V_ECO_TheoryTestDate, V_ECO_TheoryTestStatus, V_ECO_TheoryTranslation
                FROM Pre_DrivingLicense 
                WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License' LIMIT 1;
                
				SELECT COALESCE(RejectedCount, 0) INTO V_RejectedCount
                FROM Pre_VisaDetails_Duration 
                WHERE ProcessID = P_ProcessID AND StageValue = 3
				AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D850DAF56FC11F09DB4000C2971ED6B';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF (V_ECO_MaterialReceiveSts = 1) THEN
					BEGIN
						IF (V_ECO_TheoryTestStatus = 1) THEN
						BEGIN
							IF (P_ECO_TheoryTestStatus = 2) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
							END;
							ELSE 
							BEGIN
								V_Flag := 1; 
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							V_Flag := 1;
						END;
						END IF;
						
						IF (V_Flag = 1) THEN
                        BEGIN
                            IF(P_ECO_TheoryTestStatus = 1 OR V_RejectedCount < 5 OR ((COALESCE(P_ECO_TheoryTranslation, '') <> '') AND V_RejectedCount = 5)) THEN
                            BEGIN
--								START TRANSACTION;
--								SQL_SAFE_UPDATES := 0;
								UPDATE Pre_DrivingLicense
								SET
								ECO_TheoryTestDate		= P_ECO_TheoryTestDate,
								ECO_TheoryTestStatus	= P_ECO_TheoryTestStatus,
								ECO_TheoryReAttemptDate	= P_ECO_TheoryReAttemptDate,
								ECO_TheoryTranslation	= P_ECO_TheoryTranslation,
                                ECO_SafetyKitIssueSts	= 2,
								Updated					= NOW(3),
								UpdatedBy				= P_LoginID
								WHERE ProcessID = P_ProcessID;
								
								IF (P_ECO_TheoryTestStatus = 2) THEN
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									RejectedCount 		= 	RejectedCount + 1,
									LastRejectedTime	= 	NOW(3),
									Updated				= 	NOW(3),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 3
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D850DAF56FC11F09DB4000C2971ED6B';
	
									IF (COALESCE(V_ECO_TheoryTestDate, '') <> '') THEN
									BEGIN
										INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, ECO_FileOpenDate, ECO_MaterialReceiveSts, 
										ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, ECO_TheoryTranslation, 
										OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
										SELECT PDL_ID, Process_UUID, ProcessID, ECO_FileOpenDate, ECO_MaterialReceiveSts, 
										ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, ECO_TheoryTranslation, 
										OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 3
										FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
									END;
									END IF;
								END;
								ELSE
								BEGIN
--									SQL_SAFE_UPDATES := 0;
									UPDATE Pre_VisaDetails_Duration
									SET 
									EndTime 			= 	NOW(3),
									Updated				= 	NOW(3),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 3
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D850DAF56FC11F09DB4000C2971ED6B';
                                    
									IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 4 
													AND Stage_UUID = '8D850ED556FC11F09DB4000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
									BEGIN
--										SQL_SAFE_UPDATES := 0;
										UPDATE Pre_DrivingLicense
										SET
										Stage_UUID		= '8D850DAF56FC11F09DB4000C2971ED6B',
										CurrentStage	= 3,
										Updated			= NOW(3),
										UpdatedBy		= P_LoginID
										WHERE ProcessID = P_ProcessID;
							    
										INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
										VALUES
										(P_ProcessID, 4, NOW(3), V_Dept_UUID, '8D850ED556FC11F09DB4000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
									END;
									END IF;
								END;
								END IF;
								
								SELECT RejectedCount INTO V_RejectedCount
								FROM Pre_VisaDetails_Duration 
                                WHERE ProcessID = P_ProcessID AND StageValue = 3
                                AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D850DAF56FC11F09DB4000C2971ED6B' LIMIT 1;
								
								V_New_RejectedCount := CASE WHEN ((COALESCE(P_ECO_TheoryTranslation, '') <> '') AND V_RejectedCount = 6) 
														  THEN  1 ELSE 0 END;
							                                
                                IF (V_New_RejectedCount = 1) THEN
								BEGIN
									DELETE FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
									
									UPDATE Pre_VisaDetails_Duration 
                                    SET RejectedStatus = 1
                                    WHERE ProcessID = P_ProcessID AND Dept_UUID = 'B63A9F9B202211F08A98000C2971ED6B'
                                    AND Stage_UUID IN ('8D8501DB56FC11F09DB4000C2971ED6B', 
                                    '8D850C2056FC11F09DB4000C2971ED6B', '8D850DAF56FC11F09DB4000C2971ED6B');											

									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 72;
								END;
								ELSE 
                                BEGIN
									SELECT sts, 
									(CASE WHEN P_ECO_TheoryTestStatus = 1 THEN "RTA Theory Test passed.  Status updated as 'RTA Theory Test'"  
									WHEN P_ECO_TheoryTestStatus = 2 THEN "RTA Theory Test failed.  Status updated as 'RTA Theory Test'." END) msg, 
									V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid, 
									CASE WHEN V_RejectedCount < 6 THEN V_RejectedCount ELSE 'This ProcessID is not eligible for this Insitute' END
									AS reattempt_test_count ,
									CASE WHEN P_ECO_TheoryTestStatus = 1 AND P_ECO_TheoryReAttemptDate IS NOT NULL THEN P_ECO_TheoryReAttemptDate
									WHEN P_ECO_TheoryTestStatus = 1 THEN P_ECO_TheoryTestDate ELSE NULL END AS eco_rta_theory_test_status,
									CASE WHEN P_ECO_TheoryTestStatus = 1 THEN 'ECO_DRIVE_DUBAI' ELSE NULL END AS institute_type
									FROM StatusMessage as s WHERE sm_ID = 2;
								END;
                                END IF;
--								COMMIT;
							
							END;
							ELSE
							BEGIN
--								START TRANSACTION;
								INSERT INTO Pre_DrivingLicense_History(PDL_ID, ProcessID, ECO_FileOpenDate, ECO_MaterialReceiveSts, 
								ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, ECO_TheoryTranslation, 
								OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
								SELECT PDL_ID, ProcessID, ECO_FileOpenDate, ECO_MaterialReceiveSts, 
								ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, ECO_TheoryTranslation, 
								OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 3
								FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
                                
                                DELETE FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
                                
								UPDATE Pre_VisaDetails_Duration 
								SET RejectedStatus = 1
								WHERE ProcessID = P_ProcessID AND Dept_UUID = 'B63A9F9B202211F08A98000C2971ED6B'
								AND Stage_UUID IN ('8D8501DB56FC11F09DB4000C2971ED6B', 
                                '8D850C2056FC11F09DB4000C2971ED6B', '8D850DAF56FC11F09DB4000C2971ED6B');
                                
--                                COMMIT;
                                
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 72;
							END;
							END IF;
						END;
                        END IF;
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 76;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_ECO_RTA_TheoryTest', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            

                        
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_eco_rta_yardtest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_eco_yardtestdate character varying, IN p_eco_yardteststatus integer, IN p_eco_yardreattemptdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 					BIGINT;
 	V_Flag 						SMALLINT DEFAULT 0;
 	V_PDL_ID 					INT;
 	V_ECO_YardTestStatus 		INT;
    V_ECO_SafetyKitIssueSts		INT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_ECO_YardTestDate			VARCHAR(50);
    V_RejectedCount				VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, ECO_SafetyKitIssueSts, ECO_YardTestDate, ECO_YardTestStatus
                INTO V_PDL_ID, V_ECO_SafetyKitIssueSts, V_ECO_YardTestDate, V_ECO_YardTestStatus
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                                    
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
				SELECT RejectedCount INTO V_RejectedCount
                FROM Pre_VisaDetails_Duration 
                WHERE ProcessID = P_ProcessID AND StageValue = 5
				AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D85102556FC11F09DB4000C2971ED6B';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF (V_ECO_SafetyKitIssueSts = 1) THEN
					BEGIN
						IF (V_ECO_YardTestStatus = 1) THEN
						BEGIN
							IF (P_ECO_YardTestStatus = 2) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
							END;
							ELSE 
							BEGIN
								V_Flag := 1; 
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							V_Flag := 1;
						END;
						END IF;	
                            
						IF (V_Flag = 1) THEN 			
						BEGIN
--								START TRANSACTION;
--								SQL_SAFE_UPDATES := 0;
								UPDATE Pre_DrivingLicense
								SET
								ECO_YardTestDate		= P_ECO_YardTestDate,
								ECO_YardTestStatus		= P_ECO_YardTestStatus,
								ECO_YardReAttemptDate	= P_ECO_YardReAttemptDate,
								Updated					= NOW(3),
								UpdatedBy				= P_LoginID
								WHERE ProcessID = P_ProcessID;
								
								IF (P_ECO_YardTestStatus = 2) THEN
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									RejectedCount 		= 	RejectedCount + 1,
									LastRejectedTime	= 	NOW(),
									EndTime 			= 	NOW(),
									Updated				= 	NOW(),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 5
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D85102556FC11F09DB4000C2971ED6B';
	
									IF (COALESCE(V_ECO_YardTestDate,'') <> '') THEN
									BEGIN
										INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, ECO_FileOpenDate, ECO_MaterialReceiveSts, 
										ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, ECO_TheoryTranslation, 
										ECO_SafetyKitIssueSts, ECO_YardTestDate, ECO_YardTestStatus, ECO_YardReAttemptDate, 
                                        OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
										SELECT PDL_ID, Process_UUID, ProcessID, ECO_FileOpenDate, ECO_MaterialReceiveSts, 
										ECO_TheoryTestDate, ECO_TheoryTestStatus, ECO_TheoryReAttemptDate, ECO_TheoryTranslation, 
										ECO_SafetyKitIssueSts, ECO_YardTestDate, ECO_YardTestStatus, ECO_YardReAttemptDate, 
                                        OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 5
										FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
									END;
									END IF;
								END;
								ELSE
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									EndTime 			= 	NOW(),
									Updated				= 	NOW(),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 5
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D85102556FC11F09DB4000C2971ED6B';
								
									IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 6 
													AND Stage_UUID = '8D85114456FC11F09DB4000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
									BEGIN
--										SQL_SAFE_UPDATES := 0;
										UPDATE Pre_DrivingLicense
										SET
										Stage_UUID			= '8D85102556FC11F09DB4000C2971ED6B',
										CurrentStage		= 5
										WHERE ProcessID = P_ProcessID;
									
										INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
										VALUES
										(P_ProcessID, 6, NOW(3), V_Dept_UUID, '8D85114456FC11F09DB4000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
									END;
									END IF;
								END;
								END IF;

                                SELECT sts, (CASE WHEN P_ECO_YardTestStatus = 1 THEN "RTA YARD Test passed.  Status updated as 'RTA YARD Test'"  
								WHEN P_ECO_YardTestStatus = 2 THEN "RTA YARD Test failed.  Status updated as 'RTA YARD Test'" END) msg, 
                                V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid,  
                                CASE WHEN P_ECO_YardTestStatus = 1 AND P_ECO_YardReAttemptDate IS NOT NULL THEN P_ECO_YardReAttemptDate
                                WHEN P_ECO_YardTestStatus = 1 THEN P_ECO_YardTestDate ELSE NULL END AS eco_rta_yard_test_date 
                                FROM StatusMessage as s WHERE sm_ID = 2;
--								COMMIT;
							
						
							END;
							END IF;
                        END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 77;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_ECO_RTA_YardTest', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;



END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_eco_safetykitissue(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_eco_safetykitissuests integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE
	V_OrgID 					BIGINT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_ECO_TheoryTestStatus		INT;
    V_ECO_SafetyKitIssueSts		INT;
    V_RejectedCount				VARCHAR(50);
 	V_PDL_ID 					INT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, ECO_TheoryTestStatus, ECO_SafetyKitIssueSts
                INTO V_PDL_ID, V_ECO_TheoryTestStatus, V_ECO_SafetyKitIssueSts
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (V_ECO_TheoryTestStatus = 1) THEN
						BEGIN
							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							ECO_SafetyKitIssueSts 	= P_ECO_SafetyKitIssueSts,
							Updated					= NOW(3),
							UpdatedBy				= P_LoginID
							WHERE ProcessID = P_ProcessID;
							
                            IF (P_ECO_SafetyKitIssueSts = 1) THEN
							BEGIN
								UPDATE Pre_VisaDetails_Duration
								SET 
								EndTime 			= 	NOW(3),
								Updated				= 	NOW(3),
								UpdatedBy			= 	P_LoginID
								WHERE ProcessID = P_ProcessID AND StageValue = 4
								AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '8D850ED556FC11F09DB4000C2971ED6B';
								
								IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 5 
												 AND Stage_UUID = '8D85102556FC11F09DB4000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
								BEGIN
--									SQL_SAFE_UPDATES := 0;
									UPDATE Pre_DrivingLicense
									SET
									Stage_UUID			= '8D850ED556FC11F09DB4000C2971ED6B',
									CurrentStage		= 4,
									Updated				= NOW(3),
									UpdatedBy			= P_LoginID
									WHERE ProcessID = P_ProcessID;
                            
									INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
									VALUES
									(P_ProcessID, 5, NOW(3), V_Dept_UUID, '8D85102556FC11F09DB4000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
								END;
								END IF;
							END;
							END IF;
						
							SELECT sts, (CASE WHEN P_ECO_SafetyKitIssueSts = 1 THEN "Safety Kit issued and status updated to 'Safety Kit'"  
							ELSE "Safety Kit not issued and status not updated to 'Safety Kit'" END) msg, V_PDL_ID AS pdl_autoincr,
							P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_ECO_SafetyKitIssue', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_edi_filedate(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_dlstatus character varying, IN p_institutetype character varying, IN p_primaryclient_uuid character varying, IN p_client_uuid character varying, IN p_edi_fileopendate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 				BIGINT;
 	V_PDL_ID 				INT;
 	V_IsDLSkip 				INT;
    V_Ageing 				INT;
    V_SponsorType 			INT;
    V_SessionID				VARCHAR(50);
    V_Process_UUID			VARCHAR(50);
    V_OEIDNo				VARCHAR(50);
 	V_Dept_UUID				VARCHAR(50);
    V_EDI_FileOpenDate		VARCHAR(50);
    V_DLStatus				VARCHAR(50);
    V_LeftStageID			VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID, Process_UUID, OEIDNo, IsDLSkip 
                INTO V_SessionID, V_Process_UUID, V_OEIDNo, V_IsDLSkip
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
                SELECT (CASE WHEN SponsorType = 'FREELANCE_VISA' THEN 1 ELSE 0 END)  
                INTO V_SponsorType
				FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT EDI_FileOpenDate, DLStatus, LeftStageID INTO V_EDI_FileOpenDate, V_DLStatus, V_LeftStageID
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
				IF(P_DLStatus = 'ISSUE_NEW_DRIVING_LICENSE') THEN
				BEGIN
					IF(P_InstituteType = 'EMIRATES_DRIVING_INSTITUTE') THEN
					BEGIN
						IF (COALESCE(V_LeftStageID, '') = '') THEN
						BEGIN
							IF NOT EXISTS(SELECT 'X' FROM Pre_DrivingLicense_History WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID 
											AND Stage_UUID = '764550742BB511F0AFA9000C2971ED6B' AND RejectedStage = 3 ORDER BY Created DESC LIMIT 1) THEN	
							BEGIN
								IF NOT EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID 
														AND (EDI_FileOpenDate IS NOT NULL OR ECO_FileOpenDate IS NOT NULL) LIMIT 1) THEN
								BEGIN
									
									IF (COALESCE(V_SessionID, '') <> '') THEN
									BEGIN
										IF ((COALESCE(V_OEIDNo, '') <> '') OR (V_SponsorType = 1)) THEN
										BEGIN
											IF (COALESCE(V_DLStatus, '') <> ('EXISTING_DRIVING_LICENSE') OR COALESCE(V_DLStatus, '') <> ('NO_DRIVING_LICENSE')) THEN		
											BEGIN
--												START TRANSACTION;
												IF NOT EXISTS (SELECT 'X' FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID LIMIT 1) THEN
												BEGIN
													INSERT INTO Pre_DrivingLicense(Process_UUID, ProcessID, EDI_FileOpenDate, 
													EDI_MaterialReceiveSts, DLStatus, OrgID, CreatedBy, Created, RowStatus, 
													Stage_UUID, CurrentStage, SessionID)
													VALUES
													(V_Process_UUID, P_ProcessID, P_EDI_FileOpenDate, 
													2, 'ISSUE_NEW_DRIVING_LICENSE', P_OrgID, P_LoginID, NOW(3), 'A', 
													'764549912BB511F0AFA9000C2971ED6B', 1, V_SessionID);
													
--													SQL_SAFE_UPDATES := 0;
													UPDATE Pre_VisaDetails
													SET 
													PrimaryClient_UUID	= P_PrimaryClient_UUID,
													Client_UUID			= P_Client_UUID
													WHERE ProcessID = P_ProcessID;

													IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID 
																		AND Stage_UUID = '764549912BB511F0AFA9000C2971ED6B' 
                                                                        AND StageValue = 1 AND ProcessID = P_ProcessID LIMIT 1) THEN
													BEGIN
														INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, Dept_UUID, 
														Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
														VALUES
														(P_ProcessID, 1, NOW(3), NOW(3), V_Dept_UUID, '764549912BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A'),
														(P_ProcessID, 2, NOW(3), NULL, V_Dept_UUID, '76454F482BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
													END;
													END IF;
												END;
												ELSE
												BEGIN
--													SQL_SAFE_UPDATES := 0;
													UPDATE Pre_DrivingLicense
													SET
													EDI_FileOpenDate 		= P_EDI_FileOpenDate,
													Updated					= NOW(3),
													UpdatedBy				= P_LoginID
													WHERE ProcessID = P_ProcessID;
													
--													SQL_SAFE_UPDATES := 0;
													UPDATE Pre_VisaDetails
													SET 
													PrimaryClient_UUID	= P_PrimaryClient_UUID,
													Client_UUID			= P_Client_UUID
													WHERE ProcessID = P_ProcessID;
												END;
												END IF;
													
												SELECT PDL_ID INTO V_PDL_ID
												FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
												
												SELECT (CASE WHEN Stage_UUID <> '7645570C2BB511F0AFA9000C2971ED6B' 
												THEN (DATEDIFF(CURRENT_DATE, DATE(Created)) + 1) ELSE 0 END) INTO V_Ageing 
												FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
												
												SELECT sts, (CASE WHEN P_EDI_FileOpenDate IS NOT NULL THEN "Date captured and status updated as 'File Opening'"
												ELSE "Date not captured and status not updated as 'File Opening'" END) msg, 
                                                V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid, V_Ageing AS ageing
												FROM StatusMessage as s WHERE sm_ID = 2;
--												COMMIT;
											
											END;
											ELSE
											BEGIN
												SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 134;
											END;
											END IF;
										END;
										ELSE
										BEGIN
											SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
										END;
										END IF;
								END;
								ELSE 
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
								END;
								END IF;
							END;
							ELSE 
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 74;
							END;
							END IF;
							END;
							ELSE 
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 119;
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 130;
						END;
						END IF;
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 71;
					END;
					END IF;	
                END;
                ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 135;
				END;
				END IF;	
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_EDI_FileDate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
            


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_edi_lecture(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_edi_materialreceivests integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE
	V_OrgID 					BIGINT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_EDI_FileOpenDate			VARCHAR(50);
 	V_PDL_ID 					INT;
 	V_EDI_MaterialReceiveSts	INT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, EDI_FileOpenDate, EDI_MaterialReceiveSts
                INTO V_PDL_ID, V_EDI_FileOpenDate, V_EDI_MaterialReceiveSts
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (COALESCE(V_EDI_FileOpenDate, '') <> '') THEN
						BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET 						
							EDI_MaterialReceiveSts	= 	P_EDI_MaterialReceiveSts,
							Updated					= 	NOW(3),
							UpdatedBy				= 	P_LoginID
							WHERE ProcessID = P_ProcessID;
							
                            IF(P_EDI_MaterialReceiveSts = 1) THEN
                            BEGIN
								UPDATE Pre_VisaDetails_Duration
								SET 
								EndTime 		= 	NOW(3),
								Updated			= 	NOW(3),
								UpdatedBy		= 	P_LoginID
								WHERE ProcessID = P_ProcessID AND StageValue = 2
								AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '76454F482BB511F0AFA9000C2971ED6B';
								
								IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 3 
													AND Stage_UUID = '764550742BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
								BEGIN                   
									UPDATE Pre_DrivingLicense
									SET 					
									Stage_UUID		= '76454F482BB511F0AFA9000C2971ED6B',
									CurrentStage	= 2,
									Updated			= NOW(3),
									UpdatedBy		= P_LoginID
									WHERE ProcessID = P_ProcessID;
							         
									INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
									VALUES
									(P_ProcessID, 3, NOW(3), V_Dept_UUID, '764550742BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
								END;
								END IF;
							END;
                            END IF;

							SELECT sts, (CASE WHEN P_EDI_MaterialReceiveSts = 1 THEN 'Material received. Lecture stage updated successfully'  
							WHEN P_EDI_MaterialReceiveSts = 2 THEN 'Material not received. Lecture stage updated accordingly' END) AS msg, 
                            V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid 
                            FROM StatusMessage as s WHERE sm_ID = 2;							
							COMMIT;
						
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;
            
	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_EDI_Lecture', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_edi_originalreceived(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_edi_odlreceivepath character varying, IN p_edi_odl_number character varying, IN p_edi_odl_issuedate character varying, IN p_edi_odl_expirydate character varying, IN p_edi_odltrafficcode character varying, IN p_edi_odl_rawdata text, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 						BIGINT;
 	V_PDL_ID 						INT;
    V_EDI_RoadFinalTestStatus		INT;
    V_SessionID						VARCHAR(50);
 	V_Dept_UUID						VARCHAR(50);
    V_EDI_ODL_Number				VARCHAR(50);
    V_RejectedCount					VARCHAR(50);
    V_EmpID							VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, EDI_RoadFinalTestStatus, EDI_ODL_Number
                INTO V_PDL_ID, V_EDI_RoadFinalTestStatus, V_EDI_ODL_Number
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                      
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF (V_EDI_RoadFinalTestStatus = 1) THEN
					BEGIN
						SELECT EmpID INTO V_EmpID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
						
						IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE EDI_ODL_Number = P_EDI_ODL_Number
										AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE EDI_ODL_Number = P_EDI_ODL_Number AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'Driving License Number already exists' AS msg;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This Driving License Number already assigned to another Process' AS msg;									
							END;
							END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_EDI_ODL_Number
										AND EmpID <> COALESCE(V_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_EDI_ODL_Number AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'Driving License Number already exists in Employee Master' AS msg;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This Driving License Number already assigned to another Employee in Employee Master' AS msg;									
							END;
							END IF;
						END;
                        ELSE 
                        BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							EDI_ODLReceivePath 		= P_EDI_ODLReceivePath,
							EDI_ODL_Number 			= P_EDI_ODL_Number,
							EDI_ODL_IssueDate 		= P_EDI_ODL_IssueDate,
							EDI_ODL_ExpiryDate		= P_EDI_ODL_ExpiryDate,
							EDI_ODLTrafficCode		= P_EDI_ODLTrafficCode,
							EDI_ODL_RawData 		= P_EDI_ODL_RawData,
							Stage_UUID				= '7645570C2BB511F0AFA9000C2971ED6B',
							CurrentStage			= 8,
							Updated					= NOW(3),
							UpdatedBy				= P_LoginID
							WHERE ProcessID = P_ProcessID;
							
							IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 8 
											AND Stage_UUID = '7645570C2BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
							BEGIN	
								INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
								VALUES
								(P_ProcessID, 8, NOW(3), NOW(3), V_Dept_UUID, '7645570C2BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
							END;
							ELSE 
							BEGIN
								UPDATE Pre_VisaDetails_Duration
								SET 
								EndTime 			= 	NOW(3),
								Updated				= 	NOW(3),
								UpdatedBy			= 	P_LoginID
								WHERE ProcessID = P_ProcessID AND StageValue = 8
								AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '7645570C2BB511F0AFA9000C2971ED6B';
							END;
							END IF;

							SELECT sts, (CASE WHEN P_EDI_ODL_Number IS NOT NULL THEN 'Original DL received and status updated successfully'  
							ELSE 'Original DL not received and status updated successfully' END) AS msg, V_PDL_ID AS pdl_autoincr,
							P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						END;
                        END IF;
                        END IF;
					
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_EDI_OriginalReceived', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
  
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_edi_rta_assessmenttest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_edi_roadassesstestdate character varying, IN p_edi_roadassessteststatus integer, IN p_edi_roadassessreattemptdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE
	V_OrgID 						BIGINT;
 	V_Flag 							SMALLINT DEFAULT 0;
 	V_PDL_ID 						INT;
    V_EDI_YardTestStatus			INT;
    V_EDI_RoadAssessTestStatus		INT;
    V_SessionID						VARCHAR(50);
 	V_Dept_UUID						VARCHAR(50);
    V_EDI_RoadAssessTestDate		VARCHAR(50);
    V_RejectedCount					VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, EDI_YardTestStatus, EDI_RoadAssessTestDate, EDI_RoadAssessTestStatus
                INTO V_PDL_ID, V_EDI_YardTestStatus, V_EDI_RoadAssessTestDate, V_EDI_RoadAssessTestStatus
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
				SELECT RejectedCount INTO V_RejectedCount
                FROM Pre_VisaDetails_Duration 
                WHERE ProcessID = P_ProcessID AND StageValue = 6
				AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '7645551E2BB511F0AFA9000C2971ED6B';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (V_EDI_YardTestStatus = 1) THEN
						BEGIN
						IF (V_EDI_RoadAssessTestStatus = 1) THEN
						BEGIN
							IF (P_EDI_RoadAssessTestStatus = 2) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
							END;
							ELSE 
							BEGIN
								V_Flag := 1; 
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							V_Flag := 1;
						END;
						END IF;
						
						IF (V_Flag = 1) THEN			
                        BEGIN
--								START TRANSACTION;
--								SQL_SAFE_UPDATES := 0;
								UPDATE Pre_DrivingLicense
								SET
								EDI_RoadAssessTestDate		= P_EDI_RoadAssessTestDate,
								EDI_RoadAssessTestStatus	= P_EDI_RoadAssessTestStatus,
								EDI_RoadAssessReAttemptDate	= P_EDI_RoadAssessReAttemptDate,
								Updated						= NOW(3),
								UpdatedBy					= P_LoginID
								WHERE ProcessID = P_ProcessID;
									
								IF (P_EDI_RoadAssessTestStatus = 2) THEN
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									RejectedCount 		= 	RejectedCount + 1,
									LastRejectedTime	= 	NOW(),
									Updated				= 	NOW(),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 6
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '7645551E2BB511F0AFA9000C2971ED6B';
                
									IF (COALESCE(V_EDI_RoadAssessTestDate,'') <> '') THEN
									BEGIN
										INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
                                        EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, 
                                        EDI_SafetyKitIssueSts, EDI_YardTestDate, EDI_YardTestStatus, EDI_YardReAttemptDate, 
                                        EDI_RoadAssessTestDate, EDI_RoadAssessTestStatus, EDI_RoadAssessReAttemptDate, OrgID, CreatedBy, 
                                        Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
										SELECT PDL_ID, Process_UUID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
                                        EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, 
                                        EDI_SafetyKitIssueSts, EDI_YardTestDate, EDI_YardTestStatus, EDI_YardReAttemptDate, 
                                        EDI_RoadAssessTestDate, EDI_RoadAssessTestStatus, EDI_RoadAssessReAttemptDate, OrgID, CreatedBy, 
                                        Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 6
										FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
									END;
									END IF;
								END;
								ELSE
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									EndTime 			= 	NOW(),
									Updated				= 	NOW(),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 6
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '7645551E2BB511F0AFA9000C2971ED6B';
                				
									IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 7 
                                     AND Stage_UUID = '764556412BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
									BEGIN
--										SQL_SAFE_UPDATES := 0;
										UPDATE Pre_DrivingLicense
										SET
										Stage_UUID			= '7645551E2BB511F0AFA9000C2971ED6B',
										CurrentStage		= 6,
										Updated				= NOW(3),
										UpdatedBy			= P_LoginID
										WHERE ProcessID = P_ProcessID;
							    
										INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
										VALUES
										(P_ProcessID, 7, NOW(), V_Dept_UUID, '764556412BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
									END;
									END IF;
								END;
								END IF;

                                SELECT sts, (CASE WHEN P_EDI_RoadAssessTestStatus = 1 THEN "RTA Road Assessment Test passed.  Status updated as 'RTA Road Assessment'"  
								WHEN P_EDI_RoadAssessTestStatus = 2 THEN "RTA Road Assessment Test failed.  Status updated as 'RTA Road Assessment Test'" END) msg, 
                                V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid,
                                CASE WHEN P_EDI_RoadAssessTestStatus = 1 AND P_EDI_RoadAssessReAttemptDate IS NOT NULL THEN P_EDI_RoadAssessReAttemptDate
                                WHEN P_EDI_RoadAssessTestStatus = 1 THEN P_EDI_RoadAssessTestDate ELSE NULL END AS edi_rta_road_assess_test_date 
                                FROM StatusMessage as s WHERE sm_ID = 2;
								COMMIT;
							
						
							END;
							END IF;
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_EDI_RTA_AssessmentTest', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_edi_rta_finaltest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_edi_roadfinaltestdate character varying, IN p_edi_roadfinalteststatus integer, IN p_edi_roadfinalreattemptdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 						BIGINT;
 	V_Flag 							SMALLINT DEFAULT 0;
 	V_PDL_ID 						INT;
    V_EDI_RoadAssessTestStatus		INT;
    V_EDI_RoadFinalTestStatus		INT;
    V_SessionID						VARCHAR(50);
 	V_Dept_UUID						VARCHAR(50);
    V_EDI_RoadFinalTestDate			VARCHAR(50);
    V_RejectedCount					VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, EDI_RoadAssessTestStatus, EDI_RoadFinalTestDate, EDI_RoadFinalTestStatus
                INTO V_PDL_ID, V_EDI_RoadAssessTestStatus, V_EDI_RoadFinalTestDate, V_EDI_RoadFinalTestStatus
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                                    
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
				SELECT RejectedCount INTO V_RejectedCount
                FROM Pre_VisaDetails_Duration 
                WHERE ProcessID = P_ProcessID AND StageValue = 7
				AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764556412BB511F0AFA9000C2971ED6B';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (V_EDI_RoadAssessTestStatus = 1) THEN
						BEGIN
						IF (V_EDI_RoadFinalTestStatus = 1) THEN
						BEGIN
							IF (P_EDI_RoadFinalTestStatus = 2) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
							END;
							ELSE 
							BEGIN
								V_Flag := 1; 
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							V_Flag := 1;
						END;
						END IF;
						
						IF (V_Flag = 1) THEN			
                        BEGIN
--								START TRANSACTION;
--								SQL_SAFE_UPDATES := 0;
								UPDATE Pre_DrivingLicense
								SET
								EDI_RoadFinalTestDate		= P_EDI_RoadFinalTestDate,
								EDI_RoadFinalTestStatus		= P_EDI_RoadFinalTestStatus,
								EDI_RoadFinalReAttemptDate	= P_EDI_RoadFinalReAttemptDate,
								Updated						= NOW(3),
								UpdatedBy					= P_LoginID
								WHERE ProcessID = P_ProcessID;
								
								IF (P_EDI_RoadFinalTestStatus = 2) THEN
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									RejectedCount 		= 	RejectedCount + 1,
									LastRejectedTime	= 	NOW(3),
									Updated				= 	NOW(3),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 7
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764556412BB511F0AFA9000C2971ED6B';
	
									IF (COALESCE(V_EDI_RoadFinalTestDate,'') <> '') THEN
									BEGIN
										INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
                                        EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, 
                                        EDI_SafetyKitIssueSts, EDI_YardTestDate, EDI_YardTestStatus, EDI_YardReAttemptDate, EDI_RoadAssessTestDate, 
                                        EDI_RoadAssessTestStatus, EDI_RoadAssessReAttemptDate, EDI_RoadFinalTestDate, EDI_RoadFinalTestStatus, 
                                        EDI_RoadFinalReAttemptDate, OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, 
                                        Stage_UUID, CurrentStage, SessionID, RejectedStage)
										SELECT PDL_ID, Process_UUID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
                                        EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, 
                                        EDI_SafetyKitIssueSts, EDI_YardTestDate, EDI_YardTestStatus, EDI_YardReAttemptDate, EDI_RoadAssessTestDate, 
                                        EDI_RoadAssessTestStatus, EDI_RoadAssessReAttemptDate, EDI_RoadFinalTestDate, EDI_RoadFinalTestStatus, 
                                        EDI_RoadFinalReAttemptDate, OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, 
                                        Stage_UUID, CurrentStage, SessionID, 7
										FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
									END;
									END IF;
								END;
								ELSE
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									EndTime 			= 	NOW(3),
									Updated				= 	NOW(3),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 7
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764556412BB511F0AFA9000C2971ED6B';
								
									IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 8 
													AND Stage_UUID = '7645570C2BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
									BEGIN			
--										SQL_SAFE_UPDATES := 0;
										UPDATE Pre_DrivingLicense
										SET
										Stage_UUID		= '764556412BB511F0AFA9000C2971ED6B',
										CurrentStage	= 7
										WHERE ProcessID = P_ProcessID;
							    						
										INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
										VALUES
										(P_ProcessID, 8, NOW(3), V_Dept_UUID, '7645570C2BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
									END;
									END IF;
								END;
								END IF;									
                                
                                SELECT sts, (CASE WHEN P_EDI_RoadFinalTestStatus = 1 THEN "RTA Road Final Test passed.  Status updated as 'RTA Road Final Test'"  
								WHEN P_EDI_RoadFinalTestStatus = 2 THEN "RTA Road Final Test failed.  Status updated as 'RTA Road Final Test'" END) msg, 
                                V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid,
                                CASE WHEN P_EDI_RoadFinalTestStatus = 1 AND P_EDI_RoadFinalReAttemptDate IS NOT NULL THEN P_EDI_RoadFinalReAttemptDate
                                WHEN P_EDI_RoadFinalTestStatus = 1 THEN P_EDI_RoadFinalTestDate ELSE NULL END AS edi_rta_road_final_test_date 
                                FROM StatusMessage as s WHERE sm_ID = 2;
								COMMIT;
							
						
							END;
							END IF;
						END;
                        ELSE 
                        BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                        END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_EDI_RTA_FinalTest', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    



END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_edi_rta_theorytest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_edi_theorytestdate character varying, IN p_edi_theoryteststatus integer, IN p_edi_theoryreattemptdate character varying, IN p_edi_theorytranslation character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 					BIGINT;
 	V_Flag 						SMALLINT DEFAULT 0;
 	V_PDL_ID 					INT;
    V_EDI_MaterialReceiveSts	INT;
    V_EDI_TheoryTestStatus		INT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_EDI_TheoryTestDate		VARCHAR(50);
    V_EDI_TheoryTranslation		VARCHAR(50);
    V_RejectedCount				VARCHAR(50);
    V_New_RejectedCount			INT;
	v_handler_invoked TEXT;
	"ErrMsg" text;
	

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

				SELECT ProcessID, PDL_ID, EDI_MaterialReceiveSts, EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryTranslation
                INTO P_ProcessID, V_PDL_ID, V_EDI_MaterialReceiveSts, V_EDI_TheoryTestDate, V_EDI_TheoryTestStatus, V_EDI_TheoryTranslation
                FROM Pre_DrivingLicense 
                WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License' LIMIT 1;
                
				SELECT RejectedCount INTO V_RejectedCount
                FROM Pre_VisaDetails_Duration 
                WHERE ProcessID = P_ProcessID AND StageValue = 3
                AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764550742BB511F0AFA9000C2971ED6B' LIMIT 1;

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF (V_EDI_MaterialReceiveSts = 1) THEN
					BEGIN
						IF (V_EDI_TheoryTestStatus = 1) THEN
						BEGIN
							IF (P_EDI_TheoryTestStatus = 2) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
							END;
							ELSE 
							BEGIN
								V_Flag := 1; 
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							V_Flag := 1;
						END;
						END IF;
						
						IF (V_Flag = 1) THEN
                        BEGIN
                            IF(P_EDI_TheoryTestStatus = 1 OR V_RejectedCount < 5 OR ((COALESCE(P_EDI_TheoryTranslation, '') <> '') AND V_RejectedCount = 5)) THEN
                            BEGIN
--								START TRANSACTION;
--								SQL_SAFE_UPDATES := 0;
								UPDATE Pre_DrivingLicense
								SET
								EDI_TheoryTestDate		= P_EDI_TheoryTestDate,
								EDI_TheoryTestStatus	= P_EDI_TheoryTestStatus,
								EDI_TheoryReAttemptDate	= P_EDI_TheoryReAttemptDate,
								EDI_TheoryTranslation	= P_EDI_TheoryTranslation,
                                EDI_SafetyKitIssueSts	= 2,
								Updated					= NOW(3),
								UpdatedBy				= P_LoginID
								WHERE ProcessID = P_ProcessID;
								
								IF (P_EDI_TheoryTestStatus = 2) THEN
								BEGIN
									UPDATE Pre_VisaDetails_Duration
									SET 
									RejectedCount 		= 	RejectedCount + 1,
									LastRejectedTime	= 	NOW(3),
									Updated				= 	NOW(3),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 3
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764550742BB511F0AFA9000C2971ED6B';
	
									IF (COALESCE(V_EDI_TheoryTestDate,'') <> '') THEN
									BEGIN
										INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
										EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, 
										OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
										SELECT PDL_ID, Process_UUID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
										EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, 
										OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 3
										FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
									END;
									END IF;
                                    
								END;
								ELSE
								BEGIN
--									SQL_SAFE_UPDATES := 0;
									UPDATE Pre_VisaDetails_Duration
									SET 
									EndTime 			= 	NOW(3),
									Updated				= 	NOW(3),
									UpdatedBy			= 	P_LoginID
									WHERE ProcessID = P_ProcessID AND StageValue = 3
									AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764550742BB511F0AFA9000C2971ED6B';
                                    
									IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 4 
													AND Stage_UUID = '764552C72BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
									BEGIN
--										SQL_SAFE_UPDATES := 0;
										UPDATE Pre_DrivingLicense
										SET
										Stage_UUID		= '764550742BB511F0AFA9000C2971ED6B',
										CurrentStage	= 3,
										Updated			= NOW(3),
										UpdatedBy		= P_LoginID
										WHERE ProcessID = P_ProcessID;
							    
										INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
										VALUES
										(P_ProcessID, 4, NOW(3), V_Dept_UUID, '764552C72BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
									END;
									END IF;
								END;
								END IF;
                                
								SELECT RejectedCount INTO V_RejectedCount
								FROM Pre_VisaDetails_Duration 
								WHERE ProcessID = P_ProcessID AND StageValue = 3
								AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764550742BB511F0AFA9000C2971ED6B' LIMIT 1;
								
								V_New_RejectedCount := CASE WHEN ((COALESCE(P_EDI_TheoryTranslation, '') <> '') AND V_RejectedCount = 6) 
														  THEN  1 ELSE 0 END;
							
								IF (V_New_RejectedCount = 1) THEN
								BEGIN
									DELETE FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
									
									UPDATE Pre_VisaDetails_Duration 
                                    SET RejectedStatus = 1
                                    WHERE ProcessID = P_ProcessID AND Dept_UUID = 'B63A9F9B202211F08A98000C2971ED6B'
                                    AND Stage_UUID IN ('764549912BB511F0AFA9000C2971ED6B', 
                                    '76454F482BB511F0AFA9000C2971ED6B', '764550742BB511F0AFA9000C2971ED6B');											

									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 72;
								END;
								ELSE 
                                BEGIN
									SELECT sts, 
									(CASE WHEN P_EDI_TheoryTestStatus = 1 THEN "RTA Theory Test passed. Status updated as 'RTA Theory Test'"  
									WHEN P_EDI_TheoryTestStatus = 2 THEN "RTA Theory Test failed. Status updated as 'RTA Theory Test'." END) msg, 
									V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid, 
									CASE WHEN V_RejectedCount < 6 THEN V_RejectedCount ELSE 'This ProcessID is not eligible for this Insitute' END
									AS reattempt_test_count,
									CASE WHEN P_EDI_TheoryTestStatus = 1 AND P_EDI_TheoryReAttemptDate IS NOT NULL THEN P_EDI_TheoryReAttemptDate
									WHEN P_EDI_TheoryTestStatus = 1 THEN P_EDI_TheoryTestDate ELSE NULL END AS edi_rta_theory_test_date,
									CASE WHEN P_EDI_TheoryTestStatus = 1 THEN 'EMIRATES_DRIVING_INSTITUTE' ELSE NULL END AS institute_type
									FROM StatusMessage as s WHERE sm_ID = 2;
								END;
								END IF;
								COMMIT;
							
							END;
							ELSE
							BEGIN	
								START TRANSACTION;
								INSERT INTO Pre_DrivingLicense_History(PDL_ID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
								EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, 
								OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
								SELECT PDL_ID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
								EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, 
								OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 3
								FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
								
								DELETE FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
								
								UPDATE Pre_VisaDetails_Duration 
								SET RejectedStatus = 1
								WHERE ProcessID = P_ProcessID AND Dept_UUID = 'B63A9F9B202211F08A98000C2971ED6B'
								AND Stage_UUID IN ('764549912BB511F0AFA9000C2971ED6B', 
								'76454F482BB511F0AFA9000C2971ED6B', '764550742BB511F0AFA9000C2971ED6B');											
                               
								COMMIT;
								
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 72;
							END;
							END IF;
						END;
                        END IF;
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 76;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_EDI_RTA_TheoryTest', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            

                        
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_edi_rta_yardtest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_edi_yardtestdate character varying, IN p_edi_yardteststatus integer, IN p_edi_yardreattemptdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 					BIGINT;
 	V_Flag 						SMALLINT DEFAULT 0;
 	V_PDL_ID 					INT;
    V_EDI_SafetyKitIssueSts		INT;
    V_EDI_YardTestStatus		INT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_EDI_YardTestDate			VARCHAR(50);
    V_RejectedCount				VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, EDI_SafetyKitIssueSts, EDI_YardTestDate, EDI_YardTestStatus
                INTO V_PDL_ID, V_EDI_SafetyKitIssueSts, V_EDI_YardTestDate, V_EDI_YardTestStatus
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                                    
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
				SELECT RejectedCount INTO V_RejectedCount
                FROM Pre_VisaDetails_Duration 
                WHERE ProcessID = P_ProcessID AND StageValue = 5
				AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764554292BB511F0AFA9000C2971ED6B' LIMIT 1;
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF (V_EDI_SafetyKitIssueSts = 1) THEN
					BEGIN
						IF (V_EDI_YardTestStatus = 1) THEN
						BEGIN
							IF (P_EDI_YardTestStatus = 2) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
							END;
							ELSE 
							BEGIN
								V_Flag := 1; 
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							V_Flag := 1;
						END;
						END IF;	
                            
						IF (V_Flag = 1) THEN 			
						BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							EDI_YardTestDate		= P_EDI_YardTestDate,
							EDI_YardTestStatus		= P_EDI_YardTestStatus,
							EDI_YardReAttemptDate	= P_EDI_YardReAttemptDate,
							Updated					= NOW(3),
							UpdatedBy				= P_LoginID
							WHERE ProcessID = P_ProcessID;
							
							IF (P_EDI_YardTestStatus = 2) THEN
							BEGIN
								UPDATE Pre_VisaDetails_Duration
								SET 
								RejectedCount 		= 	RejectedCount + 1,
								LastRejectedTime	= 	NOW(3),
								EndTime 			= 	NOW(3),
								Updated				= 	NOW(3),
								UpdatedBy			= 	P_LoginID
								WHERE ProcessID = P_ProcessID AND StageValue = 5
								AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764554292BB511F0AFA9000C2971ED6B';

								IF (COALESCE(V_EDI_YardTestDate,'') <> '') THEN
								BEGIN
									INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
									EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, 
									EDI_SafetyKitIssueSts, EDI_YardTestDate, EDI_YardTestStatus, EDI_YardReAttemptDate, 
									OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
									SELECT PDL_ID, Process_UUID, ProcessID, EDI_FileOpenDate, EDI_MaterialReceiveSts, 
									EDI_TheoryTestDate, EDI_TheoryTestStatus, EDI_TheoryReAttemptDate, EDI_TheoryTranslation, 
									EDI_SafetyKitIssueSts, EDI_YardTestDate, EDI_YardTestStatus, EDI_YardReAttemptDate, 
									OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 5
									FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
								END;
								END IF;
							END;
							ELSE
							BEGIN
								UPDATE Pre_VisaDetails_Duration
								SET 
								EndTime 			= 	NOW(3),
								Updated				= 	NOW(3),
								UpdatedBy			= 	P_LoginID
								WHERE ProcessID = P_ProcessID AND StageValue = 5
								AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764554292BB511F0AFA9000C2971ED6B';
							
								IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 6 
												AND Stage_UUID = '7645551E2BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
								BEGIN
--									SQL_SAFE_UPDATES := 0;
									UPDATE Pre_DrivingLicense
									SET
									Stage_UUID			= '764554292BB511F0AFA9000C2971ED6B',
									CurrentStage		= 5
									WHERE ProcessID = P_ProcessID;
								
									INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
									VALUES
									(P_ProcessID, 6, NOW(3), V_Dept_UUID, '7645551E2BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
								END;
								END IF;
							END;
							END IF;

							SELECT sts, (CASE WHEN P_EDI_YardTestStatus = 1 THEN "RTA YARD Test passed.  Status updated as 'RTA YARD Test'"  
							WHEN P_EDI_YardTestStatus = 2 THEN "RTA YARD Test failed.  Status updated as 'RTA YARD Test'" END) msg, 
							V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid,  
							CASE WHEN P_EDI_YardTestStatus = 1 AND P_EDI_YardReAttemptDate IS NOT NULL THEN P_EDI_YardReAttemptDate
							WHEN P_EDI_YardTestStatus = 1 THEN P_EDI_YardTestDate ELSE NULL END AS edi_rta_yard_test_date 
							FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						
					
						END;
						END IF;
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 77;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_EDI_RTA_YardTest', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;



END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_edi_safetykitissue(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_edi_safetykitissuests integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 					BIGINT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_EDI_TheoryTestStatus		INT;
    V_EDI_SafetyKitIssueSts		INT;
    V_RejectedCount				VARCHAR(50);
 	V_PDL_ID 					INT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, EDI_TheoryTestStatus, EDI_SafetyKitIssueSts
                INTO V_PDL_ID, V_EDI_TheoryTestStatus, V_EDI_SafetyKitIssueSts
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (V_EDI_TheoryTestStatus = 1) THEN
						BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							EDI_SafetyKitIssueSts 	= P_EDI_SafetyKitIssueSts,
							Updated					= NOW(3),
							UpdatedBy				= P_LoginID
							WHERE ProcessID = P_ProcessID;
							
                            IF (P_EDI_SafetyKitIssueSts = 1) THEN
							BEGIN
								UPDATE Pre_VisaDetails_Duration
								SET 
								EndTime 			= 	NOW(3),
								Updated				= 	NOW(3),
								UpdatedBy			= 	P_LoginID
								WHERE ProcessID = P_ProcessID AND StageValue = 4
								AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764552C72BB511F0AFA9000C2971ED6B';
								
								IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 5 
												AND Stage_UUID = '764554292BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
								BEGIN
--									SQL_SAFE_UPDATES := 0;
									UPDATE Pre_DrivingLicense
									SET
									Stage_UUID			= '764552C72BB511F0AFA9000C2971ED6B',
									CurrentStage		= 4,
									Updated				= NOW(3),
									UpdatedBy			= P_LoginID
									WHERE ProcessID = P_ProcessID;
                            
									INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
									VALUES
									(P_ProcessID, 5, NOW(3), V_Dept_UUID, '764554292BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
								END;
								END IF;
							END;
							END IF;

							SELECT sts, (CASE WHEN P_EDI_SafetyKitIssueSts = 1 THEN "Safety Kit issued and status updated to 'Safety Kit'"  
							ELSE "Safety Kit not issued and status not updated to 'Safety Kit'" END) msg, V_PDL_ID AS pdl_autoincr,
							P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_EDI_SafetyKitIssue', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
            
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_exists(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_dlstatus character varying, IN p_primaryclient_uuid character varying, IN p_client_uuid character varying, IN p_dlexistlocationsts character varying, IN p_dlexistimagepath character varying, IN p_dlexistname character varying, IN p_dlexistnumber character varying, IN p_dlexistissuedate character varying, IN p_dlexistexpirydate character varying, IN p_dlexistdob character varying, IN p_dlexistrawdata text, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 				BIGINT;
 	V_PDL_ID 				INT;
 	V_IsDLSkip 				INT;
    V_Ageing 				INT;
    V_SponsorType			INT;
    V_SessionID				VARCHAR(50);
    V_Process_UUID			VARCHAR(50);
    V_OEIDNo				VARCHAR(50);
 	V_Dept_UUID				VARCHAR(50);
    V_DLStatus				VARCHAR(50);
    V_LeftStageID			VARCHAR(50);
    V_EmpID					VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID, Process_UUID, OEIDNo INTO V_SessionID, V_Process_UUID, V_OEIDNo
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
                SELECT (CASE WHEN SponsorType = 'FREELANCE_VISA' THEN 1 ELSE 0 END) INTO V_SponsorType
				FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT DLStatus INTO V_DLStatus
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';

				IF(P_DLStatus = 'EXISTING_DRIVING_LICENSE')THEN
				BEGIN
					IF (COALESCE(V_SessionID, '') <> '') THEN
					BEGIN
						IF ((COALESCE(V_OEIDNo, '') <> '') OR (V_SponsorType = 1)) THEN
						BEGIN
							IF (COALESCE(V_DLStatus, '') <> ('ISSUE_NEW_DRIVING_LICENSE') OR COALESCE(V_DLStatus, '') <> ('NO_DRIVING_LICENSE')) THEN		
							BEGIN
								SELECT EmpID INTO V_EmpID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
								
								IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE DLExistNumber = P_DLExistNumber
												AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A' LIMIT 1) THEN
								BEGIN 
									IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE DLExistNumber = P_DLExistNumber AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN 
										SELECT 400 AS sts, 'Driving License Number already exists' AS msg;
									END;
									ELSE 
									BEGIN
										SELECT 400 AS sts, 'This Driving License Number already assigned to another Process' AS msg;									
									END;
									END IF;
								END;
								ELSE IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_DLExistNumber
												AND EmpID <> COALESCE(V_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
								BEGIN 
									IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_DLExistNumber AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN 
										SELECT 400 AS sts, 'Driving License Number already exists in Employee Master' AS msg;
									END;
									ELSE 
									BEGIN
										SELECT 400 AS sts, 'This Driving License Number already assigned to another Employee in Employee Master' AS msg;									
									END;
									END IF;
								END;
								ELSE 
								BEGIN
									IF NOT EXISTS (SELECT 'X' FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID LIMIT 1) THEN
									BEGIN
--										START TRANSACTION;
										INSERT INTO Pre_DrivingLicense(Process_UUID, ProcessID, DLExistLocationSts, DLExistImagePath, 
										DLExistName, DLExistNumber, DLExistIssueDate, DLExistExpiryDate, DLExistDOB, DLStatus,
										DLExistRawData, OrgID, CreatedBy, Created, RowStatus, Stage_UUID, CurrentStage, SessionID)
										VALUES
										(V_Process_UUID, P_ProcessID, P_DLExistLocationSts, P_DLExistImagePath, 
										P_DLExistName, P_DLExistNumber, P_DLExistIssueDate, P_DLExistExpiryDate, 
										P_DLExistDOB, 'EXISTING_DRIVING_LICENSE', P_DLExistRawData, P_OrgID, P_LoginID, 
										NOW(3), 'A', 'B38F04BB792111F0AF81000C2971ED6B', 1, V_SessionID);
										
--										SQL_SAFE_UPDATES := 0;
										UPDATE Pre_VisaDetails
										SET 
										PrimaryClient_UUID	= P_PrimaryClient_UUID,
										Client_UUID			= P_Client_UUID
										WHERE ProcessID = P_ProcessID;
										
										IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID 
																	AND StageValue = 1 AND ProcessID = P_ProcessID LIMIT 1) THEN
										BEGIN
											INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, Dept_UUID, 
											Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
											VALUES
											(P_ProcessID, 1, NOW(3), NOW(3), V_Dept_UUID, 'B38F04BB792111F0AF81000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
										END;
										END IF;
									END;
									ELSE
									BEGIN
--										SQL_SAFE_UPDATES := 0;
										UPDATE Pre_DrivingLicense
										SET
										DLExistLocationSts		= P_DLExistLocationSts,
										DLExistImagePath		= P_DLExistImagePath,
										DLExistName				= P_DLExistName,
										DLExistNumber			= P_DLExistNumber,
										DLExistIssueDate		= P_DLExistIssueDate,
										DLExistExpiryDate		= P_DLExistExpiryDate,
										DLExistDOB				= P_DLExistDOB,
										DLExistRawData			= P_DLExistRawData,
										Updated					= NOW(3),
										UpdatedBy				= P_LoginID
										WHERE ProcessID = P_ProcessID;
														
--										SQL_SAFE_UPDATES := 0;
										UPDATE Pre_VisaDetails
										SET 
										PrimaryClient_UUID	= P_PrimaryClient_UUID,
										Client_UUID			= P_Client_UUID
										WHERE ProcessID = P_ProcessID;
									END;
									END IF;
										
									SELECT PDL_ID INTO V_PDL_ID
									FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
								
                                
                                
									SELECT sts, (CASE WHEN P_DLExistImagePath IS NOT NULL THEN "Existing Driving License saved Successfully"  
									ELSE "Existing Driving License not saved Successfully" END) msg, 
									V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid		
									FROM StatusMessage as s WHERE sm_ID = 2;
									COMMIT;
								END;
                                END IF;
                                END IF;
							
							END;
							ELSE
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 134;
							END;
							END IF;
                        END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
					END;
					END IF;
				END;	
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 135;
				END;
				END IF;	
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_Exists', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            
            


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_captainsignature(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_captainsigndocpath character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 						BIGINT;
    V_SessionID						VARCHAR(50);
 	V_Dept_UUID						VARCHAR(50);
    V_FND_Designation				VARCHAR(50);
 	V_PDL_ID 						INT;
 	V_FND_CaptainSignDocPath		VARCHAR(300);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, FND_Designation, FND_CaptainSignDocPath
                INTO V_PDL_ID, V_FND_Designation, V_FND_CaptainSignDocPath
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (COALESCE(V_FND_Designation, '') <> '') THEN
						BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							FND_CaptainSignDocPath		= 	P_FND_CaptainSignDocPath,
							Updated						= 	NOW(3),
							UpdatedBy					= 	P_LoginID
							WHERE ProcessID = P_ProcessID;
							
							UPDATE Pre_VisaDetails_Duration
							SET 
							EndTime 		= 	NOW(3),
							Updated			= 	NOW(3),
							UpdatedBy		= 	P_LoginID
							WHERE ProcessID = P_ProcessID AND StageValue = 3
							AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '76483C842BB511F0AFA9000C2971ED6B';
							
							IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 4 
											AND Stage_UUID = '76483DA62BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
							BEGIN                   
								UPDATE Pre_DrivingLicense
								SET 					
								Stage_UUID		= '76483C842BB511F0AFA9000C2971ED6B',
								CurrentStage	= 3,
								Updated			= NOW(3),
								UpdatedBy		= P_LoginID
								WHERE ProcessID = P_ProcessID;
							        
								INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
								VALUES
								(P_ProcessID, 4, NOW(3), V_Dept_UUID, '76483DA62BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
							END;
                            END IF;
										
							SELECT sts, (CASE WHEN P_FND_CaptainSignDocPath IS NOT NULL THEN "Document captured. Status updated to 'Caption Signature'"
							ELSE "Document not captured. Status not updated to 'Caption Signature'" END) msg, V_PDL_ID AS pdl_autoincr, 
                            P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
--							COMMIT;
						
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;



	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_FND_CaptainSignature', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            
            

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_designation(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_designation character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 					BIGINT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_FND_EyeTestDate			VARCHAR(50);
 	V_PDL_ID 					INT;
 	V_FND_Designation			VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, FND_EyeTestDate, FND_Designation
                INTO V_PDL_ID, V_FND_EyeTestDate, V_FND_Designation
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (COALESCE(V_FND_EyeTestDate, '') <> '') THEN
						BEGIN
							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							FND_Designation		= 	P_FND_Designation,
							Updated				= 	NOW(3),
							UpdatedBy			= 	P_LoginID
							WHERE ProcessID = P_ProcessID;
							
							UPDATE Pre_VisaDetails_Duration
							SET 
							EndTime 		= 	NOW(3),
							Updated			= 	NOW(3),
							UpdatedBy		= 	P_LoginID
							WHERE ProcessID = P_ProcessID AND StageValue = 2
							AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '3D30A8C3316211F0AFA9000C2971ED6B';
							
							IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 3 
											AND Stage_UUID = '76483C842BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
							BEGIN                   
								UPDATE Pre_DrivingLicense
								SET 					
								Stage_UUID		= '3D30A8C3316211F0AFA9000C2971ED6B',
								CurrentStage	= 2,
								Updated			= NOW(3),
								UpdatedBy		= P_LoginID
								WHERE ProcessID = P_ProcessID;
							        
								INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
								VALUES
								(P_ProcessID, 3, NOW(3), V_Dept_UUID, '76483C842BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
							END;
                            END IF;
										
							SELECT sts, (CASE WHEN P_FND_Designation IS NOT NULL THEN "Designation captured. Status updated to 'Designation'" 
							ELSE "Designation not captured. Status not updated to 'Designation'" END) msg, V_PDL_ID AS pdl_autoincr, 
                            P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_FND_Designation', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            
            

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_dlsoftcopyreceived(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_dlpath character varying, IN p_fnd_dl_number character varying, IN p_fnd_dl_issuedate character varying, IN p_fnd_dl_expirydate character varying, IN p_fnd_dltrafficcode character varying, IN p_fnd_dl_rawdata character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 						BIGINT;
 	V_PDL_ID 						INT;
    V_SessionID						VARCHAR(50);
 	V_Dept_UUID						VARCHAR(50);
    V_FND_MOIFinalPaymentDate		VARCHAR(50);
    V_FND_DL_Number					VARCHAR(50);
    V_EmpID							VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, FND_MOIFinalPaymentDate, FND_DL_Number
                INTO V_PDL_ID, V_FND_MOIFinalPaymentDate, V_FND_DL_Number
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                      
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF (COALESCE(V_FND_MOIFinalPaymentDate, '') <> '') THEN
					BEGIN
						SELECT EmpID INTO V_EmpID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
						
						IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE FND_DL_Number = P_FND_DL_Number
										AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE FND_DL_Number = P_FND_DL_Number AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'Driving License Number already exists' AS msg;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This Driving License Number already assigned to another Process' AS msg;									
							END;
							END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_FND_DL_Number
										AND EmpID <> COALESCE(V_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE DLNo = P_FND_DL_Number AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'Driving License Number already exists in Employee Master' AS msg;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This Driving License Number already assigned to another Employee in Employee Master' AS msg;									
							END;
							END IF;
						END;
                        ELSE 
                        BEGIN
							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							FND_DLPath 				= P_FND_DLPath,
							FND_DL_Number 			= P_FND_DL_Number,
							FND_DL_IssueDate 		= P_FND_DL_IssueDate,
							FND_DL_ExpiryDate		= P_FND_DL_ExpiryDate,
							FND_DLTrafficCode		= P_FND_DLTrafficCode,
							FND_DL_RawData 			= P_FND_DL_RawData,
							Updated					= NOW(3),
							UpdatedBy				= P_LoginID
							WHERE ProcessID = P_ProcessID;
							
							UPDATE Pre_VisaDetails_Duration
							SET 
							EndTime 			= 	NOW(3),
							Updated				= 	NOW(3),
							UpdatedBy			= 	P_LoginID
							WHERE ProcessID = P_ProcessID AND StageValue = 14
							AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '7648458C2BB511F0AFA9000C2971ED6B';
							
							IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 15 
											AND Stage_UUID = '7648464C2BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
							BEGIN
--								SQL_SAFE_UPDATES := 0;
								UPDATE Pre_DrivingLicense
								SET
								Stage_UUID			= '7648458C2BB511F0AFA9000C2971ED6B',
								CurrentStage		= 14
								WHERE ProcessID = P_ProcessID;
									
								INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
								VALUES
								(P_ProcessID, 15, NOW(3), V_Dept_UUID, '7648464C2BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
							END;
							END IF;

							SELECT sts, (CASE WHEN P_FND_DL_Number IS NOT NULL THEN "DL soft copy received and status updated to 'Dl Soft Copy Received'"
							ELSE "DL soft copy not received and status not updated to 'Dl Soft Copy not Received'" END) msg, V_PDL_ID AS pdl_autoincr,
							P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						END;
                        END IF;
                        END IF;
					
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_FND_DLSoftCopyReceived', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
  
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_document_submit(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_docsubmitdate date, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 					BIGINT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
 	V_PDL_ID 					INT;
 	V_FND_MOIPaymentPath		VARCHAR(300);
 	V_FND_DocSubmitDate			DATE;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, FND_MOIPaymentPath, FND_DocSubmitDate
                INTO V_PDL_ID, V_FND_MOIPaymentPath, V_FND_DocSubmitDate
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF (COALESCE(V_FND_MOIPaymentPath, '') <> '') THEN
					BEGIN
						START TRANSACTION;
--						SQL_SAFE_UPDATES := 0;
						UPDATE Pre_DrivingLicense
						SET
						FND_DocSubmitDate	= 	P_FND_DocSubmitDate,
						Updated				= 	NOW(3),
						UpdatedBy			= 	P_LoginID
						WHERE ProcessID = P_ProcessID;
						
						UPDATE Pre_VisaDetails_Duration
						SET 
						EndTime 		= 	NOW(3),
						Updated			= 	NOW(3),
						UpdatedBy		= 	P_LoginID
						WHERE ProcessID = P_ProcessID AND StageValue = 6
						AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '76483F332BB511F0AFA9000C2971ED6B';

						IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 7 
											AND Stage_UUID = '76483FF62BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
						BEGIN                   
							UPDATE Pre_DrivingLicense
							SET 					
							Stage_UUID		= '76483F332BB511F0AFA9000C2971ED6B',
							CurrentStage	= 6,
							Updated			= NOW(3),
							UpdatedBy		= P_LoginID
							WHERE ProcessID = P_ProcessID;

							INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
							VALUES
							(P_ProcessID, 7, NOW(3), V_Dept_UUID, '76483FF62BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
						END;
						END IF;
									
						SELECT sts, (CASE WHEN P_FND_DocSubmitDate IS NOT NULL THEN "Document submitted. Status updated to Document Submision"
						ELSE "Document not submitted. Status not updated to Document Submision" END) msg, 
						V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid 
						FROM StatusMessage as s WHERE sm_ID = 2;
						COMMIT;
						
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;
            
	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_FND_Document_Submit', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_eyetest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_dlstatus character varying, IN p_institutetype character varying, IN p_primaryclient_uuid character varying, IN p_client_uuid character varying, IN p_fnd_eyetestdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 				BIGINT;
 	V_PDL_ID 				INT;
 	V_IsDLSkip 				INT;
    V_Ageing 				INT;
    V_SponsorType 			INT;
    V_SessionID				VARCHAR(50);
    V_Process_UUID			VARCHAR(50);
    V_OEIDNo				VARCHAR(50);
 	V_Dept_UUID				VARCHAR(50);
    V_FND_EyeTestDate		VARCHAR(50);
    V_DLStatus				VARCHAR(50);
    V_LeftStageID			VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID, Process_UUID, OEIDNo, IsDLSkip 
                INTO V_SessionID, V_Process_UUID, V_OEIDNo, V_IsDLSkip
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
                SELECT (CASE WHEN SponsorType = 'FREELANCE_VISA' THEN 1 ELSE 0 END)  
                INTO V_SponsorType
				FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT FND_EyeTestDate, DLStatus, LeftStageID INTO V_FND_EyeTestDate, V_DLStatus, V_LeftStageID
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';

				IF(P_DLStatus = 'ISSUE_NEW_DRIVING_LICENSE') THEN
				BEGIN
					IF(P_InstituteType = 'FUJARIAH_NATIONAL_DRIVING_INSTITUTE') THEN
					BEGIN
						IF (COALESCE(V_LeftStageID, '') = '') THEN
						BEGIN
							IF NOT EXISTS(SELECT 'X' FROM Pre_DrivingLicense_History WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID 
												AND Stage_UUID = '7648417C2BB511F0AFA9000C2971ED6B' AND RejectedStage = 3 ORDER BY Created DESC LIMIT 1) THEN	
							BEGIN
								IF NOT EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID 
														AND (EDI_FileOpenDate IS NOT NULL OR ECO_FileOpenDate IS NOT NULL) LIMIT 1) THEN
								BEGIN
									
									IF (COALESCE(V_SessionID, '') <> '') THEN
									BEGIN
										IF ((COALESCE(V_OEIDNo, '') <> '') OR (V_SponsorType = 1)) THEN
										BEGIN
											IF (COALESCE(V_DLStatus, '') <> ('EXISTING_DRIVING_LICENSE') OR COALESCE(V_DLStatus, '') <> ('NO_DRIVING_LICENSE')) THEN		
											BEGIN
												START TRANSACTION;
												IF NOT EXISTS (SELECT 'X' FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID LIMIT 1) THEN
												BEGIN
													INSERT INTO Pre_DrivingLicense(Process_UUID, ProcessID, FND_EyeTestDate, DLStatus,
													OrgID, CreatedBy, Created, RowStatus, Stage_UUID, CurrentStage, SessionID)
													VALUES
													(V_Process_UUID, P_ProcessID, P_FND_EyeTestDate, 'ISSUE_NEW_DRIVING_LICENSE', 
													P_OrgID, P_LoginID, NOW(3), 'A', '764838002BB511F0AFA9000C2971ED6B', 1, V_SessionID);
													
--													SQL_SAFE_UPDATES := 0;
													UPDATE Pre_VisaDetails
													SET 
													PrimaryClient_UUID	= P_PrimaryClient_UUID,
													Client_UUID			= P_Client_UUID
													WHERE ProcessID = P_ProcessID;
                                                    
													IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID 
																		AND Stage_UUID = '764838002BB511F0AFA9000C2971ED6B' 
                                                                        AND StageValue = 1 AND ProcessID = P_ProcessID LIMIT 1) THEN
													BEGIN
														INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, Dept_UUID, 
														Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
														VALUES
														(P_ProcessID, 1, NOW(3), NOW(3), V_Dept_UUID, '764838002BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A'),
														(P_ProcessID, 2, NOW(3), NULL, V_Dept_UUID, '3D30A8C3316211F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
													END;
													END IF;
												END;
												ELSE
												BEGIN
--													SQL_SAFE_UPDATES := 0;
													UPDATE Pre_DrivingLicense
													SET
													FND_EyeTestDate 		= P_FND_EyeTestDate,
													Updated					= NOW(3),
													UpdatedBy				= P_LoginID
													WHERE ProcessID = P_ProcessID;
													
--													SQL_SAFE_UPDATES := 0;
													UPDATE Pre_VisaDetails
													SET 
													PrimaryClient_UUID	= P_PrimaryClient_UUID,
													Client_UUID			= P_Client_UUID
													WHERE ProcessID = P_ProcessID;
												END;
												END IF;
												
												SELECT PDL_ID INTO V_PDL_ID
												FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
												
												SELECT (CASE WHEN Stage_UUID <> '7648464C2BB511F0AFA9000C2971ED6B' 
												THEN (DATEDIFF(CURRENT_DATE, DATE(Created)) + 1) ELSE 0 END) INTO V_Ageing 
												FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                    
												SELECT sts, (CASE WHEN P_FND_EyeTestDate IS NOT NULL THEN "Date captured and status updated as 'Eye Test'"  
												ELSE "Date not captured and status not updated as 'Eye Test'" END) msg, 
												V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid, V_Ageing AS ageing
												FROM StatusMessage as s WHERE sm_ID = 2;
												COMMIT;
											
											END;
											ELSE
											BEGIN
												SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 134;
											END;
											END IF;
										END;
										ELSE
										BEGIN
											SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
										END;
										END IF;
									END;
									ELSE 
									BEGIN
										SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
									END;
									END IF;
								END;
								ELSE 
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 74;
								END;
								END IF;
							END;
							ELSE 
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 119;
							END;
							END IF;
						END;
						ELSE 
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 130;
						END;
						END IF;
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 71;
					END;
					END IF;	
                END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 135;
				END;
				END IF;	
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_FND_EyeTest', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_moifinalpayment(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_moifinalpaymentpath character varying, IN p_fnd_moifinalpaymentdate date, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE V_OrgID 					BIGINT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_FND_MOIStatus				INT;
 	V_PDL_ID 					INT;
    V_FND_RoadFinalTestStatus	INT;
 	V_FND_MOIFinalPaymentPath	VARCHAR(300);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, FND_MOIStatus, FND_MOIFinalPaymentPath, FND_RoadFinalTestStatus
                INTO V_PDL_ID, V_FND_MOIStatus, V_FND_MOIFinalPaymentPath, V_FND_RoadFinalTestStatus
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (V_FND_RoadFinalTestStatus = 1) THEN
						BEGIN
							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							FND_MOIFinalPaymentPath	= 	P_FND_MOIFinalPaymentPath,
                            FND_MOIFinalPaymentDate	= 	P_FND_MOIFinalPaymentDate,
							Updated					= 	NOW(3),
							UpdatedBy				= 	P_LoginID
							WHERE ProcessID = P_ProcessID;
							
							UPDATE Pre_VisaDetails_Duration
							SET 
							EndTime 		= 	NOW(3),
							Updated			= 	NOW(3),
							UpdatedBy		= 	P_LoginID
							WHERE ProcessID = P_ProcessID AND StageValue = 13
							AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764844D72BB511F0AFA9000C2971ED6B';
							
							IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 14 
											AND Stage_UUID = '7648458C2BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
							BEGIN                   
								UPDATE Pre_DrivingLicense
								SET 					
								Stage_UUID		= '764844D72BB511F0AFA9000C2971ED6B',
								CurrentStage	= 13,
								Updated			= NOW(3),
								UpdatedBy		= P_LoginID
								WHERE ProcessID = P_ProcessID;
									
								INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
								VALUES
								(P_ProcessID, 14, NOW(3), V_Dept_UUID, '7648458C2BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
							END;
							END IF;
									
							SELECT sts, (CASE WHEN P_FND_MOIFinalPaymentPath IS NOT NULL THEN "MOI Payment captured. Status updated to 'MOI Final Payment'" 
							ELSE "MOI Payment not captured. Status not updated to 'MOI Final Payment'" END) msg, 
                            V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid 
                            FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_FND_MOIFinalPayment', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            
            

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_moiinitialpayment(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_moipaymentpath character varying, IN p_fnd_moipaymentdate date, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 					BIGINT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_FND_MOIStatus				INT;
 	V_PDL_ID 					INT;
 	V_FND_MOIPaymentPath		VARCHAR(300);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, -1) <> -1) THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, FND_MOIStatus, FND_MOIPaymentPath
                INTO V_PDL_ID, V_FND_MOIStatus, V_FND_MOIPaymentPath
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (V_FND_MOIStatus = 1) THEN
						BEGIN
							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							FND_MOIPaymentPath	= 	P_FND_MOIPaymentPath,
                            FND_MOIPaymentDate	= 	P_FND_MOIPaymentDate,
							Updated				= 	NOW(3),
							UpdatedBy			= 	P_LoginID
							WHERE ProcessID = P_ProcessID;
							
							UPDATE Pre_VisaDetails_Duration
							SET 
							EndTime 		= 	NOW(3),
							Updated			= 	NOW(3),
							UpdatedBy		= 	P_LoginID
							WHERE ProcessID = P_ProcessID AND StageValue = 5
							AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '76483E732BB511F0AFA9000C2971ED6B';
							
							IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 6 
											AND Stage_UUID = '76483F332BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
							BEGIN                   
								UPDATE Pre_DrivingLicense
								SET 					
								Stage_UUID		= '76483E732BB511F0AFA9000C2971ED6B',
								CurrentStage	= 5,
								Updated			= NOW(3),
								UpdatedBy		= P_LoginID
								WHERE ProcessID = P_ProcessID;
									
								INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
								VALUES
								(P_ProcessID, 6, NOW(3), V_Dept_UUID, '76483F332BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
							END;
							END IF;
									
							SELECT sts, (CASE WHEN P_FND_MOIPaymentPath IS NOT NULL THEN "MOI Payment saved. Status updated to 'MOI Initial Payment'"  
							ELSE "MOI Payment not saved. Status not updated to 'MOI Initial Payment'" END) msg, 
                            V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid 
                            FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_FND_MOIInitialPayment', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            
            

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_moiupload(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_moiuploaddate character varying, IN p_fnd_moistatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 					BIGINT;
    V_SessionID					VARCHAR(50);
 	V_Dept_UUID					VARCHAR(50);
    V_FND_CaptainSignDocPath	VARCHAR(300);
 	V_PDL_ID 					INT;
 	V_FND_MOIUploadDate			VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                
				SELECT PDL_ID, FND_CaptainSignDocPath, FND_MOIUploadDate
                INTO V_PDL_ID, V_FND_CaptainSignDocPath, V_FND_MOIUploadDate
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';
                
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
						IF (COALESCE(V_FND_CaptainSignDocPath, '') <> '') THEN
						BEGIN
							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_DrivingLicense
							SET
							FND_MOIUploadDate	= 	P_FND_MOIUploadDate,
                            FND_MOIStatus		= 	P_FND_MOIStatus,
							Updated				= 	NOW(3),
							UpdatedBy			= 	P_LoginID
							WHERE ProcessID = P_ProcessID;
							
                            IF (P_FND_MOIStatus = 1) THEN
							BEGIN
								UPDATE Pre_VisaDetails_Duration
								SET 
								EndTime 		= 	NOW(3),
								Updated			= 	NOW(3),
								UpdatedBy		= 	P_LoginID
								WHERE ProcessID = P_ProcessID AND StageValue = 4
								AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '76483DA62BB511F0AFA9000C2971ED6B';
								
								IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 5 
												AND Stage_UUID = '76483E732BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
								BEGIN                   
									UPDATE Pre_DrivingLicense
									SET 					
									Stage_UUID		= '76483DA62BB511F0AFA9000C2971ED6B',
									CurrentStage	= 4,
									Updated			= NOW(3),
									UpdatedBy		= P_LoginID
									WHERE ProcessID = P_ProcessID;
										
									INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
									VALUES
									(P_ProcessID, 5, NOW(3), V_Dept_UUID, '76483E732BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
								END;
								END IF;
							END;
                            END IF;
		
							SELECT sts, (CASE WHEN P_FND_MOIStatus = 1 THEN "MOI uploaded successfully. Status updated to 'MOI Status Approved'"  
							WHEN P_FND_MOIStatus = 2 THEN "MOI uploaded successfully. Status updated to 'MOI Status Rejected'" END) msg, V_PDL_ID AS pdl_autoincr, 
                            P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
						END;
						END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_FND_MOIUpload', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_originalreceived(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_odl_receivedate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    V_OrgID BIGINT;
    V_SessionID VARCHAR(50);
    V_Dept_UUID VARCHAR(50);
    V_FND_DL_Number VARCHAR(50);
    V_FND_ODL_ReceiveDate VARCHAR(50);
    V_PDL_ID INT;
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declare "ErrMsg" for use in exception block
BEGIN
    SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN -- Fixed type comparison (BIGINT should be checked with IS NOT NULL)
    BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgID) THEN
            BEGIN
                SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT PDL_ID, FND_ODL_ReceiveDate, FND_DL_Number
                INTO V_PDL_ID, V_FND_ODL_ReceiveDate, V_FND_DL_Number
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                    IF (COALESCE(V_FND_DL_Number, '') <> '') THEN
                    BEGIN

                        UPDATE Pre_DrivingLicense
                        SET
                        FND_ODL_ReceiveDate = P_FND_ODL_ReceiveDate,
                        Stage_UUID = '7648464C2BB511F0AFA9000C2971ED6B',
                        CurrentStage = 15,
                        Updated = CURRENT_TIMESTAMP,
                        UpdatedBy = P_LoginID
                        WHERE ProcessID = P_ProcessID;

                        IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 15
                                        AND Stage_UUID = '7648464C2BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
                        BEGIN
                            INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                            VALUES
                            (P_ProcessID, 15, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, V_Dept_UUID, '7648464C2BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                        END;
                        ELSE
                        BEGIN
                            UPDATE Pre_VisaDetails_Duration
                            SET
                            EndTime = CURRENT_TIMESTAMP,
                            Updated = CURRENT_TIMESTAMP,
                            UpdatedBy = P_LoginID
                            WHERE Dept_UUID = V_Dept_UUID AND StageValue = 15 AND ProcessID = P_ProcessID;
                        END;
                        END IF;

                        SELECT sts, (CASE WHEN P_FND_ODL_ReceiveDate IS NOT NULL THEN 'Original DL received and status updated successfully'
                        ELSE 'Original DL not received and status not updated successfully' END) msg, V_PDL_ID AS pdl_autoincr,
                        P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
                        COMMIT;

                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
    END;
    END IF;

EXCEPTION -- EXCEPTION block moved to the end of the main BEGIN...END block
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Pre_DL_FND_OriginalReceived', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_relocatecandidate(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_relocationdate date, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

        DECLARE V_OrgID                                         BIGINT;
    V_SessionID                                 VARCHAR(50);
    V_Dept_UUID                                 VARCHAR(50);
    V_PDL_ID                                    INT;
    V_FND_SchoolFeeDate                 DATE;
    V_FND_RelocationDate                DATE;
    v_handler_invoked TEXT;

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Fixed: COALESCE with BIGINT and '' is a type mismatch. V_OrgID IS NOT NULL is the correct check.
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                                SELECT PDL_ID, FND_SchoolFeeDate, FND_RelocationDate
                INTO V_PDL_ID, V_FND_SchoolFeeDate, V_FND_RelocationDate
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';

                IF (COALESCE(V_SessionID, '') <> '') THEN -- Preserved: Checks for NOT NULL and NOT empty string for VARCHAR.
                BEGIN
                                                IF (V_FND_SchoolFeeDate IS NOT NULL) THEN -- Fixed: COALESCE with DATE and '' is a type mismatch. V_FND_SchoolFeeDate IS NOT NULL is the correct check.
                                                BEGIN

                                                        UPDATE Pre_DrivingLicense
                                                        SET
                            FND_RelocationDate  =       P_FND_RelocationDate,
                                                        Updated                         =       CURRENT_TIMESTAMP,
                                                        UpdatedBy                       =       P_LoginID
                                                        WHERE ProcessID = P_ProcessID;

                                                        UPDATE Pre_VisaDetails_Duration
                                                        SET
                                                        EndTime                 =       CURRENT_TIMESTAMP,
                                                        Updated                 =       CURRENT_TIMESTAMP,
                                                        UpdatedBy               =       P_LoginID
                                                        WHERE ProcessID = P_ProcessID AND StageValue = 8
                                                        AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764840C52BB511F0AFA9000C2971ED6B';

                                                        IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 9
                                                                                        AND Stage_UUID = '7648417C2BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
                                                        BEGIN
                                                                UPDATE Pre_DrivingLicense
                                                                SET
                                                                Stage_UUID              = '764840C52BB511F0AFA9000C2971ED6B',
                                                                CurrentStage    = 8,
                                                                Updated                 = CURRENT_TIMESTAMP,
                                                                UpdatedBy               = P_LoginID
                                                                WHERE ProcessID = P_ProcessID;

                                                                INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                                                VALUES
                                                                (P_ProcessID, 9, CURRENT_TIMESTAMP, V_Dept_UUID, '7648417C2BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                                        END;
                                                        END IF;

                                                        SELECT sts, (CASE WHEN P_FND_RelocationDate IS NOT NULL THEN 'Relocation date recorded. Status updated to ''Relocation of Candidate''' -- Fixed string literal quotes
                                                        ELSE 'Relocation date not recorded. Status not updated to ''Relocation of Candidate''' END) msg, V_PDL_ID AS pdl_autoincr,
                            P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
                                                        COMMIT;

                                                END;
                                                ELSE
                                                BEGIN
                                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68; -- Consolidated cur2 to cur
                                                END;
                                                END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123; -- Consolidated cur3 to cur
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19; -- Consolidated cur4 to cur
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20; -- Consolidated cur5 to cur
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5; -- Consolidated cur6 to cur
        END;
        END IF;

EXCEPTION
    -- Fixed: EXCEPTION block moved to the end of the BEGIN...END block to be valid PL/pgSQL syntax.
    WHEN NO_DATA_FOUND THEN
        v_handler_invoked := 'No data found'; -- Fixed: Used declared variable v_handler_invoked instead of undeclared "ErrMsg".
        Open cur for
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_handler_invoked = MESSAGE_TEXT; -- Fixed: Used declared variable v_handler_invoked instead of undeclared "ErrMsg".
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Pre_DL_FND_RelocateCandidate', v_handler_invoked);

        Open cur for
        SELECT s.sts, s.msg INTO sts, msg, v_handler_invoked AS ErrMsg -- Fixed: Used declared variable v_handler_invoked instead of undeclared "ErrMsg".
        FROM StatusMessage as s
        WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_rta_assessmenttest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_roadassesstestdate character varying, IN p_fnd_roadassessteststatus integer, IN p_fnd_roadassessreattemptdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE 
V_OrgID BIGINT;
V_Flag SMALLINT DEFAULT 0;
V_PDL_ID INT;
V_FND_YardTestStatus INT;
V_FND_RoadAssessTestStatus INT;
V_SessionID VARCHAR(50);
V_Dept_UUID VARCHAR(50);
V_FND_RoadAssessTestDate VARCHAR(50);
V_RejectedCount VARCHAR(50);
"ErrMsg" TEXT; -- Declared for error messages

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Fixed type comparison for BIGINT V_OrgID
        BEGIN
                IF EXISTS(SELECT 1 FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                                SELECT PDL_ID, FND_YardTestStatus, FND_RoadAssessTestDate, FND_RoadAssessTestStatus
                INTO V_PDL_ID, V_FND_YardTestStatus, V_FND_RoadAssessTestDate, V_FND_RoadAssessTestStatus
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License' LIMIT 1; -- Added LIMIT 1 for safety

                                SELECT RejectedCount INTO V_RejectedCount
                FROM Pre_VisaDetails_Duration
                WHERE ProcessID = P_ProcessID AND StageValue = 11
                                AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764843422BB511F0AFA9000C2971ED6B' LIMIT 1; -- Added LIMIT 1 for safety

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                                        IF (V_FND_YardTestStatus = 1) THEN
                                        BEGIN
                                                IF (V_FND_RoadAssessTestStatus = 1) THEN
                                                BEGIN
                                                        IF (P_FND_RoadAssessTestStatus = 2) THEN
                                                        BEGIN
                                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
                                                        END;
                                                        ELSE
                                                        BEGIN
                                                                V_Flag := 1;
                                                        END;
                                                        END IF;
                                                END;
                                                ELSE
                                                BEGIN
                                                        V_Flag := 1;
                                                END;
                                                END IF;

                                                IF (V_Flag = 1) THEN
                        BEGIN

                                                                UPDATE Pre_DrivingLicense
                                                                SET
                                                                FND_RoadAssessTestDate          = P_FND_RoadAssessTestDate,
                                                                FND_RoadAssessTestStatus        = P_FND_RoadAssessTestStatus,
                                                                FND_RoadAssessReAttemptDate     = P_FND_RoadAssessReAttemptDate,
                                                                Updated                                         = CURRENT_TIMESTAMP,
                                                                UpdatedBy                                       = P_LoginID
                                                                WHERE ProcessID = P_ProcessID;

                                                                IF (P_FND_RoadAssessTestStatus = 2) THEN
                                                                BEGIN
                                                                        UPDATE Pre_VisaDetails_Duration
                                                                        SET
                                                                        RejectedCount           =       RejectedCount + 1,
                                                                        LastRejectedTime        =       CURRENT_TIMESTAMP,
                                                                        Updated                         =       CURRENT_TIMESTAMP,
                                                                        UpdatedBy                       =       P_LoginID
                                                                        WHERE ProcessID = P_ProcessID AND StageValue = 11
                                                                        AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764843422BB511F0AFA9000C2971ED6B';

                                                                        IF (COALESCE(V_FND_RoadAssessTestDate,'') <> '') THEN
                                                                        BEGIN
                                                                                INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, FND_EyeTestDate, FND_Designation,
                                        FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, FND_MOIPaymentDate,
                                        FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus,
                                        FND_TheoryReAttemptDate, FND_TheoryTranslation, FND_YardTestDate, FND_YardTestStatus,
                                        FND_YardReAttemptDate, FND_RoadAssessTestDate, FND_RoadAssessReAttemptDate, FND_RoadAssessTestStatus,
                                        OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
                                                                                SELECT PDL_ID, Process_UUID, ProcessID, FND_EyeTestDate, FND_Designation,
                                        FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, FND_MOIPaymentDate,
                                        FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus,
                                        FND_TheoryReAttemptDate, FND_TheoryTranslation, FND_YardTestDate, FND_YardTestStatus,
                                        FND_YardReAttemptDate, FND_RoadAssessTestDate, FND_RoadAssessReAttemptDate, FND_RoadAssessTestStatus,
                                        OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 11
                                                                                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
                                                                        END;
                                                                        END IF;
                                                                END;
                                                                ELSE
                                                                BEGIN
                                                                        UPDATE Pre_VisaDetails_Duration
                                                                        SET
                                                                        EndTime                         =       CURRENT_TIMESTAMP,
                                                                        Updated                         =       CURRENT_TIMESTAMP,
                                                                        UpdatedBy                       =       P_LoginID
                                                                        WHERE ProcessID = P_ProcessID AND StageValue = 11
                                                                        AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764843422BB511F0AFA9000C2971ED6B';

                                                                        IF NOT EXISTS(SELECT 1 FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 12
                                                                                                        AND Stage_UUID = '764844092BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
                                                                        BEGIN

                                                                                UPDATE Pre_DrivingLicense
                                                                                SET
                                                                                Stage_UUID                      = '764843422BB511F0AFA9000C2971ED6B',
                                                                                CurrentStage            = 11,
                                                                                Updated                         = CURRENT_TIMESTAMP,
                                                                                UpdatedBy                       = P_LoginID
                                                                                WHERE ProcessID = P_ProcessID;

                                                                                INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                                                                VALUES
                                                                                (P_ProcessID, 12, CURRENT_TIMESTAMP, V_Dept_UUID, '764844092BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                                                        END;
                                                                        END IF;
                                                                END;
                                                                END IF;

                                SELECT sts, (CASE WHEN P_FND_RoadAssessTestStatus = 1 THEN 'RTA Road Assessment Test passed. Status updated as ''RTA Road Assessment'''  -- Fixed double quotes to single quotes
                                                                WHEN P_FND_RoadAssessTestStatus = 2 THEN 'RTA Road Assessment Test failed. Status updated as ''RTA Road Assessment''' END) msg, -- Fixed double quotes to single quotes
                                V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid,
                                CASE WHEN P_FND_RoadAssessTestStatus = 1 AND P_FND_RoadAssessReAttemptDate IS NOT NULL THEN P_FND_RoadAssessReAttemptDate
                                WHEN P_FND_RoadAssessTestStatus = 1 THEN P_FND_RoadAssessTestDate ELSE NULL END AS fnd_rta_road_assess_test_date
                                FROM StatusMessage as s WHERE sm_ID = 2;
--                                                                COMMIT;


                                                        END;
                                                        END IF;
                                                END;
                                                ELSE
                                                BEGIN
                                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                                                END;
                                                END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

EXCEPTION -- EXCEPTION block moved to the correct position after the main logic
            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_FND_RTA_AssessmentTest', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_rta_finaltest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_roadfinaltestdate character varying, IN p_fnd_roadfinalteststatus integer, IN p_fnd_roadfinalreattemptdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
    DECLARE
        V_OrgID BIGINT;
        V_Flag SMALLINT DEFAULT 0;
        V_PDL_ID INT;
        V_FND_RoadAssessTestStatus INT;
        V_FND_RoadFinalTestStatus INT;
        V_SessionID VARCHAR(50);
        V_Dept_UUID VARCHAR(50);
        V_FND_RoadFinalTestDate VARCHAR(50);
        V_RejectedCount VARCHAR(50);
        v_handler_invoked TEXT;
        "ErrMsg" TEXT; -- Declare "ErrMsg" for exception messages
    BEGIN
        -- The EXCEPTION block must be at the end of the main BEGIN-END block in PL/pgSQL

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (COALESCE(V_OrgID, '') <> '') THEN
        BEGIN
            IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
            BEGIN
                IF (V_OrgID = P_OrgID) THEN
                BEGIN
                    SELECT SessionID INTO V_SessionID
                    FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                    SELECT PDL_ID, FND_RoadAssessTestStatus, FND_RoadFinalTestDate, FND_RoadFinalTestStatus
                    INTO V_PDL_ID, V_FND_RoadAssessTestStatus, V_FND_RoadFinalTestDate, V_FND_RoadFinalTestStatus
                    FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                    -- Added LIMIT 1 for PostgreSQL compatibility as SELECT INTO expects at most one row, or multiple rows will raise TOO_MANY_ROWS error
                    SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License' LIMIT 1;

                    -- Added LIMIT 1 for PostgreSQL compatibility as SELECT INTO expects at most one row, or multiple rows will raise TOO_MANY_ROWS error
                    SELECT RejectedCount INTO V_RejectedCount
                    FROM Pre_VisaDetails_Duration
                    WHERE ProcessID = P_ProcessID AND StageValue = 12
                    AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764844092BB511F0AFA9000C2971ED6B' LIMIT 1;

                    IF (COALESCE(V_SessionID, '') <> '') THEN
                    BEGIN
                        IF (V_FND_RoadAssessTestStatus = 1) THEN
                        BEGIN
                            IF (V_FND_RoadFinalTestStatus = 1) THEN
                            BEGIN
                                IF (P_FND_RoadFinalTestStatus = 2) THEN
                                BEGIN
                                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
                                END;
                                ELSE
                                BEGIN
                                    V_Flag := 1;
                                END;
                                END IF;
                            END;
                            ELSE
                            BEGIN
                                V_Flag := 1;
                            END;
                            END IF;

                            IF (V_Flag = 1) THEN
                            BEGIN
                                    UPDATE Pre_DrivingLicense
                                    SET
                                    FND_RoadFinalTestDate       = P_FND_RoadFinalTestDate,
                                    FND_RoadFinalTestStatus     = P_FND_RoadFinalTestStatus,
                                    FND_RoadFinalReAttemptDate  = P_FND_RoadFinalReAttemptDate,
                                    Updated                     = CURRENT_TIMESTAMP,
                                    UpdatedBy                   = P_LoginID
                                    WHERE ProcessID = P_ProcessID;

                                    IF (P_FND_RoadFinalTestStatus = 2) THEN
                                    BEGIN
                                        UPDATE Pre_VisaDetails_Duration
                                        SET
                                        RejectedCount       = RejectedCount + 1,
                                        LastRejectedTime    = CURRENT_TIMESTAMP,
                                        Updated             = CURRENT_TIMESTAMP,
                                        UpdatedBy           = P_LoginID
                                        WHERE ProcessID = P_ProcessID AND StageValue = 12
                                        AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764844092BB511F0AFA9000C2971ED6B';

                                        IF (COALESCE(V_FND_RoadFinalTestDate,'') <> '') THEN
                                        BEGIN
                                            INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, FND_EyeTestDate, FND_Designation,
                                            FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, FND_MOIPaymentDate,
                                            FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus,
                                            FND_TheoryReAttemptDate, FND_TheoryTranslation, FND_YardTestDate, FND_YardTestStatus,
                                            FND_YardReAttemptDate, FND_RoadAssessTestDate, FND_RoadAssessReAttemptDate, FND_RoadAssessTestStatus,
                                            FND_RoadFinalTestDate, FND_RoadFinalTestStatus, FND_RoadFinalReAttemptDate, OrgID, CreatedBy,
                                            Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
                                            SELECT PDL_ID, Process_UUID, ProcessID, FND_EyeTestDate, FND_Designation,
                                            FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, FND_MOIPaymentDate,
                                            FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus,
                                            FND_TheoryReAttemptDate, FND_TheoryTranslation, FND_YardTestDate, FND_YardTestStatus,
                                            FND_YardReAttemptDate, FND_RoadAssessTestDate, FND_RoadAssessReAttemptDate, FND_RoadAssessTestStatus,
                                            FND_RoadFinalTestDate, FND_RoadFinalTestStatus, FND_RoadFinalReAttemptDate, OrgID, CreatedBy,
                                            Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 12
                                            FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
                                        END;
                                        END IF;
                                    END;
                                    ELSE
                                    BEGIN
                                        UPDATE Pre_VisaDetails_Duration
                                        SET
                                        EndTime             =   CURRENT_TIMESTAMP,
                                        Updated             =   CURRENT_TIMESTAMP,
                                        UpdatedBy           =   P_LoginID
                                        WHERE ProcessID = P_ProcessID AND StageValue = 12
                                        AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764844092BB511F0AFA9000C2971ED6B';

                                        IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 13
                                                        AND Stage_UUID = '764844D72BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
                                        BEGIN
                                            UPDATE Pre_DrivingLicense
                                            SET
                                            Stage_UUID      = '764844092BB511F0AFA9000C2971ED6B',
                                            CurrentStage    = 12,
                                            Updated         = CURRENT_TIMESTAMP,
                                            UpdatedBy       = P_LoginID
                                            WHERE ProcessID = P_ProcessID;

                                            INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                            VALUES
                                            (P_ProcessID, 13, CURRENT_TIMESTAMP, V_Dept_UUID, '764844D72BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                        END;
                                        END IF;
                                    END;
                                    END IF;

                                    SELECT sts, (CASE WHEN P_FND_RoadFinalTestStatus = 1 THEN 'RTA Road Final Test passed. Status updated as ''RTA Road Final Test'''
                                    WHEN P_FND_RoadFinalTestStatus = 2 THEN 'RTA Road Final Test failed. Status updated as ''RTA Road Final Test''' END) msg,
                                    V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid,
                                    CASE WHEN P_FND_RoadFinalTestStatus = 1 AND P_FND_RoadFinalReAttemptDate IS NOT NULL THEN P_FND_RoadFinalReAttemptDate
                                    WHEN P_FND_RoadFinalTestStatus = 1 THEN P_FND_RoadFinalTestDate ELSE NULL END AS FND_rta_road_final_test_date
                                    FROM StatusMessage as s WHERE sm_ID = 2;
                                    COMMIT;

                            END;
                            END IF;
                        END;
                        ELSE
                        BEGIN
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                        END;
                        END IF;
                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            "ErrMsg" := 'No data found';
            Open cur for
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;
            ROLLBACK; -- Ensure transaction is rolled back on error

        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
            INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
            VALUES ('Insert_Pre_DL_FND_RTA_FinalTest', "ErrMsg");

            Open cur for
            SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
            FROM StatusMessage as s
            WHERE sm_id = 11;
            ROLLBACK; -- Ensure transaction is rolled back on error

    END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_rta_theorytest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_theorytestdate character varying, IN p_fnd_theoryteststatus integer, IN p_fnd_theoryreattemptdate character varying, IN p_fnd_theorytranslation character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
    DECLARE
        V_OrgID BIGINT;
        V_Flag SMALLINT DEFAULT 0;
        V_PDL_ID INT;
        V_FND_TheoryTestStatus INT;
        V_SessionID VARCHAR(50);
        V_Dept_UUID VARCHAR(50);
        V_FND_TheoryTestDate VARCHAR(50);
        V_RejectedCount VARCHAR(50);
        V_New_RejectedCount INT;
        V_FND_RelocationDate DATE;
        v_handler_invoked TEXT;
        "ErrMsg" TEXT; -- Declared for exception handling
    BEGIN
        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN
        BEGIN
            IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
            BEGIN
                IF (V_OrgID = P_OrgID) THEN
                BEGIN
                    SELECT SessionID INTO V_SessionID
                    FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                    SELECT PDL_ID, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus
                    INTO V_PDL_ID, V_FND_RelocationDate, V_FND_TheoryTestDate, V_FND_TheoryTestStatus
                    FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                    SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License' LIMIT 1;

                    SELECT RejectedCount INTO V_RejectedCount
                    FROM Pre_VisaDetails_Duration
                    WHERE ProcessID = P_ProcessID AND StageValue = 9
                    AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '7648417C2BB511F0AFA9000C2971ED6B';

                    IF (V_SessionID IS NOT NULL) THEN
                    BEGIN
                        IF (V_FND_RelocationDate IS NOT NULL) THEN
                        BEGIN
                            IF (V_FND_TheoryTestStatus = 1) THEN
                            BEGIN
                                IF (P_FND_TheoryTestStatus = 2) THEN
                                BEGIN
                                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
                                END;
                                ELSE
                                BEGIN
                                    V_Flag := 1;
                                END;
                                END IF;
                            END;
                            ELSE
                            BEGIN
                                V_Flag := 1;
                            END;
                            END IF;

                            IF (V_Flag = 1) THEN
                            BEGIN
                                IF(P_FND_TheoryTestStatus = 1 OR V_RejectedCount::INT < 5 OR ((P_FND_TheoryTranslation IS NOT NULL) AND V_RejectedCount::INT = 5)) THEN
                                BEGIN

                                    UPDATE Pre_DrivingLicense
                                    SET
                                    FND_TheoryTestDate = P_FND_TheoryTestDate,
                                    FND_TheoryTestStatus = P_FND_TheoryTestStatus,
                                    FND_TheoryReAttemptDate = P_FND_TheoryReAttemptDate,
                                    FND_TheoryTranslation = P_FND_TheoryTranslation,
                                    Updated = CURRENT_TIMESTAMP,
                                    UpdatedBy = P_LoginID
                                    WHERE ProcessID = P_ProcessID;

                                    IF (P_FND_TheoryTestStatus = 2) THEN
                                    BEGIN
                                        UPDATE Pre_VisaDetails_Duration
                                        SET
                                        RejectedCount = (RejectedCount::INT + 1)::TEXT, -- Cast to INT for arithmetic, then back to TEXT for VARCHAR column
                                        LastRejectedTime = CURRENT_TIMESTAMP,
                                        Updated = CURRENT_TIMESTAMP,
                                        UpdatedBy = P_LoginID
                                        WHERE ProcessID = P_ProcessID AND StageValue = 9
                                        AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '7648417C2BB511F0AFA9000C2971ED6B';

                                        IF (V_FND_TheoryTestDate IS NOT NULL) THEN
                                        BEGIN
                                            INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, FND_EyeTestDate, FND_Designation,
                                            FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, FND_MOIPaymentDate,
                                            FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus,
                                            FND_TheoryReAttemptDate, FND_TheoryTranslation, OrgID, CreatedBy, Created, UpdatedBy, Updated,
                                            RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
                                            SELECT PDL_ID, Process_UUID, ProcessID, FND_EyeTestDate, FND_Designation,
                                            FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, FND_MOIPaymentDate,
                                            FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus,
                                            FND_TheoryReAttemptDate, FND_TheoryTranslation, OrgID, CreatedBy, Created, UpdatedBy, Updated,
                                            RowStatus, Stage_UUID, CurrentStage, SessionID, 9
                                            FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
                                        END;
                                        END IF;
                                    END;
                                    ELSE
                                    BEGIN

                                        UPDATE Pre_VisaDetails_Duration
                                        SET
                                        EndTime = CURRENT_TIMESTAMP,
                                        Updated = CURRENT_TIMESTAMP,
                                        UpdatedBy = P_LoginID
                                        WHERE ProcessID = P_ProcessID AND StageValue = 9
                                        AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '7648417C2BB511F0AFA9000C2971ED6B';

                                        IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 10
                                                        AND Stage_UUID = '764842512BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
                                        BEGIN

                                            UPDATE Pre_DrivingLicense
                                            SET
                                            Stage_UUID = '7648417C2BB511F0AFA9000C2971ED6B',
                                            CurrentStage = 9,
                                            Updated = CURRENT_TIMESTAMP,
                                            UpdatedBy = P_LoginID
                                            WHERE ProcessID = P_ProcessID;

                                            INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                            VALUES
                                            (P_ProcessID, 10, CURRENT_TIMESTAMP, V_Dept_UUID, '764842512BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                        END;
                                        END IF;
                                    END;
                                    END IF;

                                    SELECT RejectedCount INTO V_RejectedCount
                                    FROM Pre_VisaDetails_Duration
                                    WHERE ProcessID = P_ProcessID AND StageValue = 9
                                    AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '7648417C2BB511F0AFA9000C2971ED6B';

                                    V_New_RejectedCount := CASE WHEN ((P_FND_TheoryTranslation IS NOT NULL) AND V_RejectedCount::INT = 6) THEN 1 ELSE 0 END;

                                    IF (V_New_RejectedCount = 1) THEN
                                    BEGIN
                                        DELETE FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;

                                        UPDATE Pre_VisaDetails_Duration
                                        SET RejectedStatus = 1
                                        WHERE ProcessID = P_ProcessID AND Dept_UUID = 'B63A9F9B202211F08A98000C2971ED6B'
                                        AND Stage_UUID IN ('764838002BB511F0AFA9000C2971ED6B', '3D30A8C3316211F0AFA9000C2971ED6B',
                                        '76483C842BB511F0AFA9000C2971ED6B', '76483DA62BB511F0AFA9000C2971ED6B', '76483E732BB511F0AFA9000C2971ED6B',
                                        '76483F332BB511F0AFA9000C2971ED6B', '76483FF62BB511F0AFA9000C2971ED6B', '764840C52BB511F0AFA9000C2971ED6B',
                                        '7648417C2BB511F0AFA9000C2971ED6B');

                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 72;
                                    END;
                                    ELSE
                                    BEGIN
                                        SELECT sts, (CASE WHEN P_FND_TheoryTestStatus = 1 THEN 'RTA Theory Test passed. Status updated as ''RTA Theory Test'''
                                        WHEN P_FND_TheoryTestStatus = 2 THEN 'RTA Theory Test failed. Status updated as ''RTA Theory Test''' END) msg,
                                        V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid,
                                        CASE WHEN V_RejectedCount::INT < 6 THEN V_RejectedCount ELSE 'This ProcessID is not eligible for this Insitute' END
                                        AS reattempt_test_count ,
                                        CASE WHEN P_FND_TheoryTestStatus = 1 AND P_FND_TheoryReAttemptDate IS NOT NULL THEN P_FND_TheoryReAttemptDate
                                        WHEN P_FND_TheoryTestStatus = 1 THEN P_FND_TheoryTestDate ELSE NULL END AS fnd_rta_theory_test_date,
                                        CASE WHEN P_FND_TheoryTestStatus = 1 THEN 'FUJARIAH_NATIONAL_DRIVING_INSTITUTE' ELSE NULL END AS institute_type
                                        FROM StatusMessage as s WHERE sm_ID = 2;
                                    END;
                                    END IF;
                                    COMMIT;

                                END;
                                ELSE
                                BEGIN

                                    INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, FND_EyeTestDate, FND_Designation,
                                    FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, FND_MOIPaymentDate,
                                    FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus,
                                    FND_TheoryReAttemptDate, FND_TheoryTranslation, OrgID, CreatedBy, Created, UpdatedBy, Updated,
                                    RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
                                    SELECT PDL_ID, Process_UUID, ProcessID, FND_EyeTestDate, FND_Designation,
                                    FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, FND_MOIPaymentDate,
                                    FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus,
                                    FND_TheoryReAttemptDate, FND_TheoryTranslation, OrgID, CreatedBy, Created, UpdatedBy, Updated,
                                    RowStatus, Stage_UUID, CurrentStage, SessionID, 9
                                    FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;

                                    DELETE FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;

                                    UPDATE Pre_VisaDetails_Duration
                                    SET RejectedStatus = 1
                                    WHERE ProcessID = P_ProcessID AND Dept_UUID = 'B63A9F9B202211F08A98000C2971ED6B'
                                    AND Stage_UUID IN ('764838002BB511F0AFA9000C2971ED6B', '3D30A8C3316211F0AFA9000C2971ED6B',
                                    '76483C842BB511F0AFA9000C2971ED6B', '76483DA62BB511F0AFA9000C2971ED6B', '76483E732BB511F0AFA9000C2971ED6B',
                                    '76483F332BB511F0AFA9000C2971ED6B', '76483FF62BB511F0AFA9000C2971ED6B', '764840C52BB511F0AFA9000C2971ED6B',
                                    '7648417C2BB511F0AFA9000C2971ED6B');

                                    COMMIT;

                                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 72;
                                END;
                                END IF;
                            END;
                            END IF;
                        END;
                        ELSE
                        BEGIN
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                        END;
                        END IF;
                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            "ErrMsg" := 'No data found';
            OPEN cur FOR
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
            INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
            VALUES ('Insert_Pre_DL_FND_RTA_TheoryTest', "ErrMsg");

            OPEN cur FOR
            SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
            FROM StatusMessage as s
            WHERE sm_id = 11;
    END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_rta_yardtest(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_yardtestdate character varying, IN p_fnd_yardteststatus integer, IN p_fnd_yardreattemptdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE 
V_OrgID BIGINT;
V_Flag  SMALLINT DEFAULT 0;
V_PDL_ID   INT;
V_FND_TheoryTestStatus  INT;
V_FND_YardTestStatus INT;
V_SessionID VARCHAR(50);
V_Dept_UUID  VARCHAR(50);
V_FND_YardTestDate  VARCHAR(50);
V_RejectedCount  VARCHAR(50);
v_handler_invoked TEXT;

BEGIN

        BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                                SELECT PDL_ID, FND_TheoryTestStatus, FND_YardTestDate, FND_YardTestStatus
                INTO V_PDL_ID, V_FND_TheoryTestStatus, V_FND_YardTestDate, V_FND_YardTestStatus
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';

                                SELECT RejectedCount INTO V_RejectedCount
                FROM Pre_VisaDetails_Duration
                WHERE ProcessID = P_ProcessID AND StageValue = 10
                                AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764842512BB511F0AFA9000C2971ED6B';

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                                        IF (V_FND_TheoryTestStatus = 1) THEN
                                        BEGIN
                                                IF (V_FND_YardTestStatus = 1) THEN
                                                BEGIN
                                                        IF (P_FND_YardTestStatus = 2) THEN
                                                        BEGIN
                                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 118;
                                                        END;
                                                        ELSE
                                                        BEGIN
                                                                V_Flag := 1;
                                                        END;
                                                        END IF;
                                                END;
                                                ELSE
                                                BEGIN
                                                        V_Flag := 1;
                                                END;
                                                END IF;

                                                IF (V_Flag = 1) THEN
                        BEGIN

                                                                UPDATE Pre_DrivingLicense
                                                                SET
                                                                FND_YardTestDate                = P_FND_YardTestDate,
                                                                FND_YardTestStatus              = P_FND_YardTestStatus,
                                                                FND_YardReAttemptDate   = P_FND_YardReAttemptDate,
                                                                Updated                                 = CURRENT_TIMESTAMP,
                                                                UpdatedBy                               = P_LoginID
                                                                WHERE ProcessID = P_ProcessID;

                                                                IF (P_FND_YardTestStatus = 2) THEN
                                                                BEGIN
                                                                        UPDATE Pre_VisaDetails_Duration
                                                                        SET
                                                                        RejectedCount           =       RejectedCount + 1,
                                                                        LastRejectedTime        =       CURRENT_TIMESTAMP,
                                                                        EndTime                         =       CURRENT_TIMESTAMP,
                                                                        Updated                         =       CURRENT_TIMESTAMP,
                                                                        UpdatedBy                       =       P_LoginID
                                                                        WHERE ProcessID = P_ProcessID AND StageValue = 10
                                                                        AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764842512BB511F0AFA9000C2971ED6B';

                                                                        IF (COALESCE(V_FND_YardTestDate,'') <> '') THEN
                                                                        BEGIN
                                                                                INSERT INTO Pre_DrivingLicense_History(PDL_ID, Process_UUID, ProcessID, FND_EyeTestDate, FND_Designation,
                                        FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, FND_MOIPaymentDate,
                                        FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus,
                                        FND_TheoryReAttemptDate, FND_TheoryTranslation, FND_YardTestDate, FND_YardTestStatus,
                                        FND_YardReAttemptDate, OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID,
                                        CurrentStage, SessionID, RejectedStage)
                                                                                SELECT PDL_ID, Process_UUID, ProcessID, FND_EyeTestDate, FND_Designation,
                                        FND_CaptainSignDocPath, FND_MOIUploadDate, FND_MOIStatus, FND_MOIPaymentPath, FND_MOIPaymentDate,
                                        FND_DocSubmitDate, FND_SchoolFeeDate, FND_RelocationDate, FND_TheoryTestDate, FND_TheoryTestStatus,
                                        FND_TheoryReAttemptDate, FND_TheoryTranslation, FND_YardTestDate, FND_YardTestStatus,
                                        FND_YardReAttemptDate, OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID,
                                        CurrentStage, SessionID, 10
                                                                                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;
                                                                        END;
                                                                        END IF;
                                                                END;
                                                                ELSE
                                                                BEGIN
                                                                        UPDATE Pre_VisaDetails_Duration
                                                                        SET
                                                                        EndTime                         =       CURRENT_TIMESTAMP,
                                                                        Updated                         =       CURRENT_TIMESTAMP,
                                                                        UpdatedBy                       =       P_LoginID
                                                                        WHERE ProcessID = P_ProcessID AND StageValue = 10
                                                                        AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '764842512BB511F0AFA9000C2971ED6B';

                                                                        IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 11
                                                                                                        and Stage_UUID = '764843422BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
                                                                        BEGIN

                                                                                UPDATE Pre_DrivingLicense
                                                                                SET
                                                                                Stage_UUID                             = '764842512BB511F0AFA9000C2971ED6B',
                                                                                CurrentStage                    = 10
                                                                                WHERE ProcessID = P_ProcessID;

                                                                                INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                                                                VALUES
                                                                                (P_ProcessID, 11, CURRENT_TIMESTAMP, V_Dept_UUID, '764843422BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                                                        END;
                                                                        END IF;
                                                                END;
                                                                END IF;

                                SELECT sts, (CASE WHEN P_FND_YardTestStatus = 1 THEN 'RTA YARD Test passed. Status updated as ''RTA YARD Test'''
                                                                WHEN P_FND_YardTestStatus = 2 THEN 'RTA YARD Test failed. Status updated as ''RTA YARD Test''' END) msg,
                                V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid,
                                CASE WHEN P_FND_YardTestStatus = 1 AND P_FND_YardReAttemptDate IS NOT NULL THEN P_FND_YardReAttemptDate
                                WHEN P_FND_YardTestStatus = 1 THEN P_FND_YardTestDate ELSE NULL END AS fnd_rta_yard_test_date
                                FROM StatusMessage as s WHERE sm_ID = 2;
                                                                COMMIT;



                                                        END;
                                                        END IF;
                        END;
                                                ELSE
                                                BEGIN
                                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                                                END;
                                                END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

    EXCEPTION
            WHEN NO_DATA_FOUND THEN
                v_handler_invoked := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS v_handler_invoked = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_FND_RTA_YardTest', v_handler_invoked);

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, v_handler_invoked AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    END;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_fnd_schoolfeesubmit(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_fnd_schoolfeedate date, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

    DECLARE V_OrgID                     BIGINT;
    V_SessionID                 VARCHAR(50);
    V_Dept_UUID                 VARCHAR(50);
    V_PDL_ID                    INT;
    V_FND_DocSubmitDate         DATE;
    V_FND_SchoolFeeDate         DATE;
    v_handler_invoked           TEXT; -- Declared but not used, leave as per rule #1
    "ErrMsg"                          TEXT; -- Declare "ErrMsg" for error handling

BEGIN

    SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN -- Fixed: COALESCE(BIGINT, '') <> '' is a type error
    BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgID) THEN
            BEGIN
                SELECT SessionID INTO V_SessionID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT PDL_ID, FND_DocSubmitDate, FND_SchoolFeeDate
                INTO V_PDL_ID, V_FND_DocSubmitDate, V_FND_SchoolFeeDate
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Driving License';

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                        IF (V_FND_DocSubmitDate IS NOT NULL) THEN -- Fixed: COALESCE(DATE, '') <> '' is a type error
                        BEGIN

                            UPDATE Pre_DrivingLicense
                            SET
                            FND_SchoolFeeDate   =   P_FND_SchoolFeeDate,
                            Updated             =   CURRENT_TIMESTAMP,
                            UpdatedBy           =   P_LoginID
                            WHERE ProcessID = P_ProcessID;

                            UPDATE Pre_VisaDetails_Duration
                            SET
                            EndTime         =   CURRENT_TIMESTAMP,
                            Updated         =   CURRENT_TIMESTAMP,
                            UpdatedBy       =   P_LoginID
                            WHERE ProcessID = P_ProcessID AND StageValue = 7
                            AND Dept_UUID = V_Dept_UUID AND Stage_UUID = '76483FF62BB511F0AFA9000C2971ED6B';

                            IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID AND StageValue = 8
                                            AND Stage_UUID = '764840C52BB511F0AFA9000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
                            BEGIN
                                UPDATE Pre_DrivingLicense
                                SET
                                Stage_UUID      = '76483FF62BB511F0AFA9000C2971ED6B',
                                CurrentStage    = 7,
                                Updated         = CURRENT_TIMESTAMP,
                                UpdatedBy       = P_LoginID
                                WHERE ProcessID = P_ProcessID;

                                INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                VALUES
                                (P_ProcessID, 8, CURRENT_TIMESTAMP, V_Dept_UUID, '764840C52BB511F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                            END;
                            END IF;

                            SELECT sts, (CASE WHEN P_FND_SchoolFeeDate IS NOT NULL THEN 'DL School Fee date saved. Status updated to ''DL School Fee Submission''' -- Fixed: Changed " to '
                            ELSE 'DL School Fee date not saved. Status not updated to ''DL School Fee Submission''' END) msg, -- Fixed: Changed " to '
                            V_PDL_ID AS pdl_autoincr, P_ProcessID AS processid
                            FROM StatusMessage as s WHERE sm_ID = 2;
--                            COMMIT;

                        END;
                        ELSE
                        BEGIN
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
    END;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Pre_DL_FND_SchoolFeeSubmit', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_leftstage(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_stage_uuid character varying, IN p_leftdate character varying, IN p_leftstatus character varying, IN p_leftstageimagepath character varying, IN p_remarks character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE 
V_OrgID  BIGINT;
v_handler_invoked TEXT;
"ErrMsg" TEXT;

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (COALESCE(V_OrgID, '') <> '') THEN
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1) THEN
                                BEGIN

			                    INSERT INTO Pre_LeftStageDetails(ProcessID, LeftStageID, LeftDate, LeftStatus, LeftStageImagePath, Remarks, Created, CreatedBy, OrgID)
			                    VALUES
			                    (P_ProcessID, P_Stage_UUID, P_LeftDate, P_LeftStatus, P_LeftStageImagePath, P_Remarks, CURRENT_TIMESTAMP, P_LoginID, P_OrgID);

			                    UPDATE Pre_DrivingLicense
			                    SET
			                    LeftStageID                         = P_Stage_UUID,
			                    LeftStageImagePath          = P_LeftStageImagePath,
			                                        Updated                                 = CURRENT_TIMESTAMP,
			                                        UpdatedBy                               = P_LoginID
			                    WHERE ProcessID = P_ProcessID;
			
			                    SELECT s.sts, s.msg INTO sts, msg, 1 AS is_left FROM StatusMessage as s WHERE sm_Id = 128;
--                    COMMIT;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 123;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

        EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_LeftStage', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_leftstage_resume(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_stage_uuid character varying, IN p_resumedate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

        DECLARE
        V_OrgID                 BIGINT;
        V_LeftStageID   VARCHAR(50);
        v_handler_invoked TEXT;
        "ErrMsg" TEXT; -- Declared "ErrMsg" for use in exception block

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID; -- Removed LIMIT 1 (redundant for SELECT INTO)

        IF (V_OrgID IS NOT NULL) THEN -- Corrected type comparison (BIGINT should not be compared to empty string)
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN -- Removed LIMIT 1
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID LIMIT 1) THEN -- Removed LIMIT 1
                                BEGIN
                                        IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID AND COALESCE(LeftStageID, '') <> '' LIMIT 1) THEN -- Removed LIMIT 1
                                        BEGIN
                                                IF EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE OrgID = P_OrgID
                                                                        AND ProcessID = P_ProcessID AND COALESCE(LeftStageID, '') <> 'CANCELLATION' LIMIT 1) THEN -- Removed LIMIT 1
                                                BEGIN

                                                        -- Fix for MySQL-specific UPDATE ... ORDER BY ... LIMIT syntax
                                                        UPDATE Pre_LeftStageDetails
                                                        SET
                                                                ResumeDate              = P_ResumeDate,
                                                                Updated                 = CURRENT_TIMESTAMP,
                                                                UpdatedBy               = P_LoginID
                                                        WHERE PLS_ID = (SELECT PLS_ID FROM Pre_LeftStageDetails
                                                                                        WHERE ProcessID = P_ProcessID AND LeftStageID = P_Stage_UUID
                                                                                        ORDER BY PLS_ID DESC LIMIT 1);

                                                        UPDATE Pre_DrivingLicense
                                                        SET
                                                                LeftStageID     = NULL,
                                                                Updated                 = CURRENT_TIMESTAMP,
                                                                UpdatedBy               = P_LoginID
                                                        WHERE ProcessID = P_ProcessID;

                                                        SELECT LeftStageID INTO V_LeftStageID FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID;

                                                        SELECT s.sts, s.msg INTO sts, msg, 0 AS is_left FROM StatusMessage as s WHERE sm_Id = 129;
                                                        COMMIT;
                                                END;
                                                ELSE
                                                BEGIN
                                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 133;
                                                END;
                                                END IF;
                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 130;
                                        END;
                                        END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 123;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;
    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Pre_DL_LeftStage_Resume', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_dl_skip(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_dept_uuid character varying, IN p_isdlskip integer, IN p_dlstatus character varying, IN p_dlskipreason character varying, IN p_dlskipremarks character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

        DECLARE V_OrgID                         BIGINT;
    V_SessionID                 VARCHAR(50);
    V_Process_UUID              VARCHAR(50);
    V_OEIDNo                    VARCHAR(50);
    v_handler_invoked TEXT; -- This variable is used for error messages, replacing the undeclared '"ErrMsg"'

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Fixed: V_OrgID is BIGINT, cannot compare with empty string. Check for NOT NULL.
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID, Process_UUID, OEIDNo INTO V_SessionID, V_Process_UUID, V_OEIDNo
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                                IF (COALESCE(V_SessionID, '') <> '') THEN
                                BEGIN
                                        IF (COALESCE(P_DLStatus, '') = 'NO_DRIVING_LICENSE') THEN
                                        BEGIN
                                                IF NOT EXISTS(SELECT 'X' FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1) THEN

                                                BEGIN
                                                        IF (COALESCE(P_Dept_UUID, '') = 'B63A9F9B202211F08A98000C2971ED6B') THEN
                                                        BEGIN
                                                                INSERT INTO Pre_DrivingLicense(Process_UUID, ProcessID, DLStatus, DLSkipReason,
                                DLSkipRemarks, OrgID, CreatedBy, Created, RowStatus, SessionID)
                                                                VALUES
                                                                (V_Process_UUID, P_ProcessID, 'NO_DRIVING_LICENSE', P_DLSkipReason,
                                P_DLSkipRemarks, P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A', V_SessionID);

                                                                UPDATE Pre_VisaDetails
                                                                SET
                                                                IsDLSkip                = P_IsDLSkip,
                                                                Updated                 = CURRENT_TIMESTAMP,
                                                                UpdatedBy               = P_LoginID
                                                                WHERE ProcessID = P_ProcessID;

                                                                IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 1
                                                                                                AND ProcessID = P_ProcessID AND Dept_UUID = 'B63AA2BA202211F08A98000C2971ED6B' LIMIT 1) THEN
                                                                BEGIN
                                                                        INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                                                        VALUES
                                                                        (P_ProcessID, 1, CURRENT_TIMESTAMP, 'B63AA2BA202211F08A98000C2971ED6B', 'A8D7015B72C211F096A2000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                                                END;
                                                                END IF;

                                                                SELECT s.sts, s.msg INTO sts, msg, 1 AS is_skip FROM StatusMessage as s WHERE sm_Id = 131;
                                                        END;
                                                        ELSE
                                                        BEGIN
                                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 65;
                                                        END;
                                                        END IF;
                                                END;
                                                ELSE
                                                BEGIN
                                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 132;
                                                END;
                                                END IF;
                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 135;
                                        END;
                                        END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 123;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

        EXCEPTION -- Exception block moved to the end of the main BEGIN block
            WHEN NO_DATA_FOUND THEN
                v_handler_invoked := 'No data found'; -- Replaced undeclared '"ErrMsg"' with 'v_handler_invoked'
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS v_handler_invoked = MESSAGE_TEXT; -- Replaced undeclared '"ErrMsg"' with 'v_handler_invoked'
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_DL_Skip', v_handler_invoked);
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, v_handler_invoked AS ErrMsg -- Replaced '"ErrMsg"' with 'v_handler_invoked'
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_doc_collection(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_passportno character varying, IN p_passportname character varying, IN p_passport_issuedate character varying, IN p_passport_expirydate character varying, IN p_passport_docpath character varying, IN p_passport_adddocpath character varying, IN p_dob date, IN p_nationality integer, IN p_nationalidpath json, IN p_passport_rawdata text, IN p_sponsortype character varying, IN p_address character varying, IN p_category character varying, IN p_visit_visapath character varying, IN p_agency_spoc character varying, IN p_designation character varying, IN p_personalphotopath character varying, IN p_homecountrydlpath character varying, IN p_offerletterpath character varying, IN p_loanpaperpath character varying, IN p_rtatestpath character varying, IN p_sessionid character varying, IN p_surname character varying, IN p_gender character varying, IN p_deductionamount double precision, IN p_email character varying, IN p_personal_countrycode character varying, IN p_personal_contactno character varying, IN p_emergency_countrycode character varying, IN p_emergency_contactno character varying, IN p_emergency_contactname character varying, IN p_emergency_contactrelation character varying, IN p_emergency_cntotherrelation character varying, IN p_primaryclient_uuid character varying, IN p_client_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE V_OrgID 			BIGINT;
    V_PVD_ID			BIGINT;
    V_MOHREStatus		INT;
    V_MOLStatus			INT;
    V_Ageing 			INT;
    V_EmpID 			VARCHAR(50);
    V_Process_UUID 		VARCHAR(50);
    V_Category 			VARCHAR(50);
    V_OrgCode 			VARCHAR(50);
    V_ProcessID 		VARCHAR(50);
v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN
				IF(COALESCE(P_ProcessID, '') = '') THEN
				BEGIN
					IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE SessionID = P_SessionID LIMIT 1) THEN
					BEGIN
						IF(COALESCE(P_SessionID, '') <> '') THEN
						BEGIN
							SELECT EmpID INTO V_EmpID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                            
                            IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE Email = P_Email
											AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE Email = P_Email AND RowStatus = 'A' LIMIT 1) THEN
								BEGIN 
									SELECT 400 AS sts, 'EmailID already exists' AS msg;
								END;
								ELSE 
								BEGIN
									SELECT 400 AS sts, 'This EmailID already assigned to another Process' AS msg;									
								END;
								END IF;
							END;                            
							ELSE IF EXISTS(SELECT 'X' FROM Employee WHERE EmailID = P_Email AND EmpID <> COALESCE(V_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								IF EXISTS(SELECT 'X' FROM Employee WHERE EmailID = P_Email AND RowStatus = 'A' LIMIT 1) THEN
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 17;
								END;
								ELSE 
								BEGIN
									SELECT 400 AS sts, 'This EmailID already assigned to another Employee' AS msg;									
								END;
								END IF;
							END;
							ELSE IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE PassportNo = P_PassportNo
											AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE PassportNo = P_PassportNo
																					AND RowStatus = 'A' LIMIT 1) THEN
								BEGIN 
									SELECT 400 AS sts, 'Passport Number already exists' AS msg;
								END;
								ELSE 
								BEGIN
									SELECT 400 AS sts, 'This Passport Number already assigned to another Process' AS msg;									
								END;
								END IF;
							END;
							ELSE IF EXISTS(SELECT 'X' FROM Passport WHERE PPNo = P_PassportNo
											AND PassportStatusType = 'N' AND EmpID <> COALESCE(V_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								IF EXISTS(SELECT 'X' FROM Passport WHERE PPNo = P_PassportNo
															AND PassportStatusType = 'N' AND RowStatus = 'A' LIMIT 1) THEN
								BEGIN 
									SELECT 400 AS sts, 'Passport Number already exists in Employee Master' AS msg;
								END;
								ELSE 
								BEGIN
									SELECT 400 AS sts, 'This Passport Number already assigned to another Employee in Employee Master' AS msg;									
								END;
								END IF;
							END;
							ELSE IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE Personal_ContactNo = P_Personal_ContactNo
										AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE Personal_ContactNo = P_Personal_ContactNo AND RowStatus = 'A' LIMIT 1) THEN
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 105;
								END;
								ELSE 
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 105;
								END;
								END IF;
							END;
							ELSE IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE Emergency_ContactNo = P_Emergency_ContactNo 
										AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE Emergency_ContactNo = P_Emergency_ContactNo AND RowStatus = 'A' LIMIT 1) THEN
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 106;
								END;
								ELSE 
								BEGIN
									SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 106;							
								END;
								END IF;
							END;
							
							ELSE
							BEGIN
								IF NOT EXISTS (SELECT 'X' FROM Pre_VisaDetails WHERE PassportNo = P_PassportNo LIMIT 1) THEN
								BEGIN
--									START TRANSACTION;
									V_Process_UUID := UPPER(REPLACE(UUID(), '-', ''));
								
									SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;
									
									SELECT ProcessID INTO V_ProcessID FROM Pre_VisaDetails WHERE OrgID = P_OrgID ORDER BY PVD_ID DESC LIMIT 1;

									IF (COALESCE(V_ProcessID, '') = '') THEN
									BEGIN
										V_ProcessID := CONCAT('PRE', V_OrgCode,'0000');
									END;
									END IF;
								
									V_ProcessID := CASE WHEN CAST(SUBSTR(V_ProcessID, -4) AS INT) < 9 THEN CONCAT('PRE', V_OrgCode,'000', SUBSTR(V_ProcessID, -4)+1)
														WHEN CAST(SUBSTR(V_ProcessID, -4) AS INT) < 99 THEN CONCAT('PRE', V_OrgCode,'00', SUBSTR(V_ProcessID, -4)+1)
														WHEN CAST(SUBSTR(V_ProcessID, -4) AS INT) < 999 THEN CONCAT('PRE', V_OrgCode,'0', SUBSTR(V_ProcessID, -4)+1)
														WHEN CAST(SUBSTR(V_ProcessID, -4) AS INT) < 9999 THEN CONCAT('PRE', V_OrgCode, SUBSTR(V_ProcessID, -4)+1)  
												  END;     

									INSERT INTO Pre_VisaDetails(Process_UUID, ProcessID, PassportNo, PassportName, Passport_IssueDate, 
                                    Passport_ExpiryDate, Passport_DocPath, Passport_AddDocPath, DOB, Nationality, NationalIDPath, 
                                    Passport_RawData, SponsorType, Address, Category, Visit_VisaPath, Agency_Spoc, Designation, 
                                    PersonalPhotoPath, HomeCountryDLPath, OfferLetterPath, LoanPaperPath, RTATestPath, Surname, 
                                    Gender, DeductionAmount, Email, Personal_CountryCode, Personal_ContactNo, Emergency_CountryCode, 
                                    Emergency_ContactNo, Emergency_ContactName, Emergency_ContactRelation, Emergency_CntOtherRelation, 
									PrimaryClient_UUID, Client_UUID, OrgID, CreatedBy, Created, RowStatus, Stage_UUID, 
                                    CurrentStage, SessionID)
									VALUES
									(V_Process_UUID, V_ProcessID, P_PassportNo, P_PassportName, P_Passport_IssueDate, 
                                    P_Passport_ExpiryDate, P_Passport_DocPath, P_Passport_AddDocPath, P_DOB, P_Nationality, P_NationalIDPath, 
                                    P_Passport_RawData, P_SponsorType, P_Address, P_Category, P_Visit_VisaPath, P_Agency_Spoc, P_Designation, 
                                    P_PersonalPhotoPath, P_HomeCountryDLPath, P_OfferLetterPath, P_LoanPaperPath, P_RTATestPath, P_Surname, 
                                    P_Gender, P_DeductionAmount, P_Email, P_Personal_CountryCode, P_Personal_ContactNo, P_Emergency_CountryCode, 
                                    P_Emergency_ContactNo, P_Emergency_ContactName, P_Emergency_ContactRelation, P_Emergency_CntOtherRelation, 
                                    P_PrimaryClient_UUID, P_Client_UUID, P_OrgID, P_LoginID, NOW(3), 'A', '8EE41A2028E311F0AFA9000C2971ED6B', 
                                    1, P_SessionID);

									IF NOT EXISTS (SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 1 AND ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1) THEN
									BEGIN 
										INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, RejectedCount, LastRejectedTime, 
										Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
										VALUES
										(V_ProcessID, 1, NOW(3), NOW(3), 0, NULL, 'B63A98CB202211F08A98000C2971ED6B', '8EE41A2028E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
										
										IF (P_SponsorType IN ('ALIGN', 'SYNERGY')) THEN
										BEGIN
											INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, RejectedCount, LastRejectedTime, 
											Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
											VALUES
											(V_ProcessID, 6, NOW(3), NULL, 0, NULL, 'B63A98CB202211F08A98000C2971ED6B', '8EE4230028E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
										END;
										ELSE IF (P_SponsorType <> 'FREELANCE_VISA') THEN
										BEGIN
											INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, RejectedCount, LastRejectedTime, 
											Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
											VALUES
											(V_ProcessID, 2, NOW(3), NULL, 0, NULL, 'B63A98CB202211F08A98000C2971ED6B', '8EE4207128E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
										END;
										END IF;
										END IF;
									END;
									END IF;
									
									SELECT MAX(PVD_ID) INTO V_PVD_ID FROM Pre_VisaDetails LIMIT 1;
                                    
									SELECT (CASE WHEN Stage_UUID <> 'B63A98CB202211F08A98000C2971ED6B' 
									THEN (DATEDIFF(CURRENT_DATE, DATE(Created)) + 1) ELSE 0 END) INTO V_Ageing 
                                    FROM Pre_VisaDetails WHERE ProcessID = V_ProcessID LIMIT 1;
                                    
									SELECT sts, CONCAT('Document Collection ', LOWER(msg)) msg, 
                                    V_PVD_ID AS pvd_autoincr, V_ProcessID AS processid, V_Ageing AS ageing
                                    FROM StatusMessage as s WHERE sm_ID = 1;
									COMMIT;
									END;
								ELSE
								BEGIN
									SELECT sts, CONCAT('Passport Number ', msg) AS msg FROM StatusMessage as s WHERE sm_ID = 4;
								END;
								END IF;
							END;
                            END IF;
                            END IF;
                            END IF;
                            END IF;
                            END IF;
                            END IF;
						END;
						ELSE
						BEGIN
							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 48;
						END;
						END IF;
					END;  
					ELSE  
					BEGIN  
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 47;
					END;  
					END IF;
                    
				END;
				ELSE IF EXISTS (SELECT 'X' FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1) THEN
				BEGIN
					START TRANSACTION;
					SELECT MOHREStatus, MOLStatus, Category
                    INTO V_MOHREStatus, V_MOLStatus, V_Category 
                    FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
					
					IF(V_MOHREStatus = 3 OR V_MOLStatus = 3) THEN
					BEGIN
						INSERT INTO Pre_VisaDetails_History(PVD_ID, ProcessID, PassportNo, PassportName, Passport_IssueDate, Passport_ExpiryDate, 
                        Passport_DocPath, Passport_AddDocPath, DOB, Nationality, NationalIDPath, Passport_RawData, SponsorType, Address, Category,
                        Visit_VisaPath, Agency_Spoc, Designation, PersonalPhotoPath, HomeCountryDLPath, OfferLetterPath, LoanPaperPath, 
                        RTATestPath, Surname, Gender, DeductionAmount, Email, Personal_CountryCode, Personal_ContactNo, Emergency_CountryCode, 
                        Emergency_ContactNo, Emergency_ContactName, Emergency_ContactRelation, Emergency_CntOtherRelation, PrimaryClient_UUID, 
                        Client_UUID, OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, RejectedStage)
						SELECT PVD_ID, ProcessID, PassportNo, PassportName, Passport_IssueDate, Passport_ExpiryDate, 
                        Passport_DocPath, Passport_AddDocPath, DOB, Nationality, NationalIDPath, Passport_RawData, SponsorType, Address, Category,
                        Visit_VisaPath, Agency_Spoc, Designation, PersonalPhotoPath, HomeCountryDLPath, OfferLetterPath, LoanPaperPath, 
                        RTATestPath, Surname, Gender, DeductionAmount, Email, Personal_CountryCode, Personal_ContactNo, Emergency_CountryCode, 
                        Emergency_ContactNo, Emergency_ContactName, Emergency_ContactRelation, Emergency_CntOtherRelation, PrimaryClient_UUID, 
                        Client_UUID, OrgID, CreatedBy, Created, UpdatedBy, Updated, RowStatus, Stage_UUID, CurrentStage, SessionID, 
                        (CASE WHEN V_MOHREStatus = 3 THEN 2 ELSE 3 END)
						FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID;	
					END;
					END IF;
					
--					SQL_SAFE_UPDATES := 0;
					UPDATE Pre_VisaDetails
					SET
					PassportNo					= P_PassportNo,
					PassportName				= P_PassportName,
					Passport_IssueDate			= P_Passport_IssueDate,
					Passport_ExpiryDate			= P_Passport_ExpiryDate,
					Passport_DocPath			= P_Passport_DocPath,
					Passport_AddDocPath			= P_Passport_AddDocPath,
					DOB							= P_DOB,
					Nationality					= P_Nationality, 
                    NationalIDPath				= P_NationalIDPath,
					Passport_RawData			= P_Passport_RawData,
					SponsorType					= P_SponsorType,
					Address						= P_Address,
					Category					= P_Category,
					Visit_VisaPath				= P_Visit_VisaPath,
					Agency_Spoc					= P_Agency_Spoc,
					Designation					= P_Designation,
					PersonalPhotoPath			= P_PersonalPhotoPath,
					
					HomeCountryDLPath			= P_HomeCountryDLPath,
					OfferLetterPath				= P_OfferLetterPath,
					LoanPaperPath				= P_LoanPaperPath,
					RTATestPath					= P_RTATestPath,
					SessionID					= P_SessionID,
					Surname						= P_Surname,
					Gender						= P_Gender,
					DeductionAmount				= P_DeductionAmount,
					Email						= P_Email,
					Personal_CountryCode		= P_Personal_CountryCode,
					Personal_ContactNo			= P_Personal_ContactNo,
					Emergency_CountryCode		= P_Emergency_CountryCode,
					Emergency_ContactNo			= P_Emergency_ContactNo,
					Emergency_ContactName		= P_Emergency_ContactName,
					Emergency_ContactRelation	= P_Emergency_ContactRelation,
					Emergency_CntOtherRelation	= P_Emergency_CntOtherRelation, 	
					PrimaryClient_UUID			= P_PrimaryClient_UUID,
					Client_UUID					= P_Client_UUID,
					Updated						= NOW(3),
					UpdatedBy					= P_LoginID,
					OrgID 						= P_OrgID
					WHERE ProcessID = P_ProcessID;
					
					UPDATE Pre_VisaDetails_Duration
					SET 
					EndTime 		= NOW(3),
					Updated			= NOW(3),
					UpdatedBy		= P_LoginID
					WHERE StageValue = 1 AND ProcessID = P_ProcessID AND OrgID = P_OrgID;
                    
					SELECT PVD_ID INTO V_PVD_ID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID;
					
					SELECT (CASE WHEN Stage_UUID <> 'B63A98CB202211F08A98000C2971ED6B' 
					THEN (DATEDIFF(CURRENT_DATE, DATE(Created)) + 1) ELSE 0 END) INTO V_Ageing 
					FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
                                    
					SELECT sts, CONCAT('Document Collection ', LOWER(msg)) msg, 
                    V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid, V_Ageing AS ageing 
                    FROM StatusMessage as s WHERE sm_ID = 2;
					COMMIT;
				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
				END;
				END IF;
				END IF;
			
            END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;


					

    EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_Doc_Collection', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    	
						
        
            
            
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_e_visa_details(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_evisapath character varying, IN p_evisa_fileno character varying, IN p_evisa_issuedate character varying, IN p_evisa_receiveddate character varying, IN p_evisa_expirydate character varying, IN p_evisa_profession character varying, IN p_imm_contractpath character varying, IN p_thirdpartycontractpath character varying, IN p_evisa_rawdata text, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE
V_OrgID                         BIGINT;
V_PVD_ID                       INT;
V_SessionID                 VARCHAR(50);
V_MOLStatus                 VARCHAR(50);
V_SponsorType               VARCHAR(50);
V_Category                  VARCHAR(50);
V_SignMOL_DocPath   VARCHAR(500);
V_EVisaPath                 VARCHAR(500);
"ErrMsg" TEXT;

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID, PVD_ID, SponsorType, Category, MOLStatus, SignMOL_DocPath, EVisaPath
                INTO V_SessionID, V_PVD_ID, V_SponsorType, V_Category, V_MOLStatus, V_SignMOL_DocPath, V_EVisaPath
                FROM Pre_VisaDetails
                WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                                        IF ((V_SponsorType IN ('ALIGN', 'SYNERGY')) OR
                                                (V_SponsorType NOT IN ('ALIGN', 'SYNERGY') AND (COALESCE(V_SignMOL_DocPath, '') <> '')))THEN
                                        BEGIN

                                                UPDATE Pre_VisaDetails
                                                SET
                                                EVisaPath                               = P_EVisaPath,
                                                EVisa_FileNo                    = P_EVisa_FileNo,
                                                EVisa_IssueDate                 = P_EVisa_IssueDate,
                        						EVisa_ReceivedDate              = P_EVisa_ReceivedDate,
                                                EVisa_ExpiryDate                = P_EVisa_ExpiryDate,
                                                EVisa_Profession                = P_EVisa_Profession,
                        						IMM_ContractPath                = P_IMM_ContractPath,
                                                ThirdPartyContractPath  = P_ThirdPartyContractPath,
                                                EVisa_RawData                   = P_EVisa_RawData,
                                                Updated                                 = CURRENT_TIMESTAMP,
                                                UpdatedBy                               = P_LoginID
                                                WHERE ProcessID = P_ProcessID;

                                                UPDATE Pre_VisaDetails_Duration
                                                SET
                                                EndTime                 =       CURRENT_TIMESTAMP,
                                                Updated                 =       CURRENT_TIMESTAMP,
                                                UpdatedBy               =       P_LoginID
                                                WHERE StageValue = 6 AND ProcessID = P_ProcessID;

                                                IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE ProcessID = P_ProcessID AND ((V_Category = 'INSIDE' AND StageValue = 7) OR (V_Category = 'OUTSIDE' AND StageValue = 8))) THEN
                                                BEGIN

                                                        UPDATE Pre_VisaDetails
                                                        SET
                                                        Stage_UUID              = '8EE4230028E311F0AFA9000C2971ED6B',
                                                        CurrentStage    = 6
                                                        WHERE ProcessID = P_ProcessID;

                                                        INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime,
                            							Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                                        VALUES
                                                        (P_ProcessID,
                            							CASE WHEN V_Category = 'INSIDE' THEN 7 WHEN V_SponsorType IN ('ALIGN', 'SYNERGY') THEN 8 ELSE 9 END,
                            							CURRENT_TIMESTAMP, 'B63A98CB202211F08A98000C2971ED6B',
                                                        CASE WHEN V_Category = 'INSIDE' THEN '8EE423C328E311F0AFA9000C2971ED6B'
                            							WHEN V_SponsorType IN ('ALIGN', 'SYNERGY') THEN '4217D39E8EDA11F0AF81000C2971ED6B' ELSE '8EE4247728E311F0AFA9000C2971ED6B' END,
                            							P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');

                            							IF (V_Category = 'INSIDE') THEN
                                                        BEGIN
                                                                IF EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE ProcessID = P_ProcessID AND StageValue = 8) THEN
                                                                BEGIN

                                                                        UPDATE Pre_VisaDetails_Duration
                                                                        SET EndTime = NULL
                                                                        WHERE ProcessID = P_ProcessID AND Stage_UUID = '4217D39E8EDA11F0AF81000C2971ED6B';
                                                                END;
                                                                END IF;
                                                        END;
                            							END IF;
                                                END;
                                                END IF;

                                                SELECT sts, (CASE WHEN V_EVisaPath IS NULL THEN 'E-Visa saved sucessfully'
						                        ELSE CONCAT('E-Visa ', LOWER(msg)) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid
						                        FROM StatusMessage as s WHERE sm_ID = 2;
--                                                COMMIT;

                    END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                                        END;
                                        END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

EXCEPTION
            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_E_Visa_Details', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_emiratesid(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_eidpath character varying, IN p_eid_appnumber character varying, IN p_eid_applocation character varying, IN p_eid_appdate character varying, IN p_eid_apptime character varying, IN p_eid_rawdata text, IN p_eidstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    V_OrgID BIGINT;
    V_SessionID VARCHAR(50);
    V_PVD_ID INT;
    V_EIDPath VARCHAR(300);
    V_TawjeehPath VARCHAR(300);
    V_MedicalPath VARCHAR(300);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declared "ErrMsg" as it is used in the exception block
BEGIN
    SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN -- Fix: For BIGINT, COALESCE(V_OrgID, '') <> '' becomes V_OrgID IS NOT NULL
    BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgID) THEN
            BEGIN
                SELECT SessionID, PVD_ID, MedicalPath, TawjeehPath, EIDPath
                INTO V_SessionID, V_PVD_ID, V_MedicalPath, V_TawjeehPath, V_EIDPath
                FROM Pre_VisaDetails
                WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                IF (V_SessionID IS NOT NULL AND V_SessionID <> '') THEN -- Fix: COALESCE(VARCHAR, '') <> ''
                BEGIN
                    IF ((V_TawjeehPath IS NOT NULL AND V_TawjeehPath <> '') OR (V_MedicalPath IS NOT NULL AND V_MedicalPath <> '')) THEN -- Fix: COALESCE(VARCHAR, '') <> ''
                    BEGIN

                        IF (P_EIDStatus = 1) THEN
                        BEGIN
                            UPDATE Pre_VisaDetails
                            SET
                            EIDPath = P_EIDPath,
                            EID_AppNumber = P_EID_AppNumber,
                            EID_AppLocation = P_EID_AppLocation,
                            EID_AppDate = P_EID_AppDate,
                            EID_AppTime = P_EID_AppTime,
                            EID_RawData = P_EID_RawData,
                            EIDStatus = P_EIDStatus,
                            Updated = CURRENT_TIMESTAMP,
                            UpdatedBy = P_LoginID
                            WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1
                        END;
                        ELSIF (P_EIDStatus = 2) THEN -- Fix: ELSE IF to ELSIF
                        BEGIN
                            UPDATE Pre_VisaDetails
                            SET
                            EIDPath = P_EIDPath,
                            EID_AppNumber = P_EID_AppNumber,
                            EID_AppLocation = NULL,
                            EID_AppDate = NULL,
                            EID_AppTime = NULL,
                            EID_RawData = P_EID_RawData,
                            EIDStatus = P_EIDStatus,
                            Updated = CURRENT_TIMESTAMP,
                            UpdatedBy = P_LoginID
                            WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1
                        END;
                        ELSE
                        BEGIN
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 75;
                        END;
                        END IF;

                        UPDATE Pre_VisaDetails_Duration
                        SET
                        EndTime = CURRENT_TIMESTAMP,
                        Updated = CURRENT_TIMESTAMP,
                        UpdatedBy = P_LoginID
                        WHERE StageValue = 11 AND ProcessID = P_ProcessID;

                        IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 12 AND ProcessID = P_ProcessID LIMIT 1) THEN
                        BEGIN
                            UPDATE Pre_VisaDetails
                            SET
                            Stage_UUID = '8EE425FD28E311F0AFA9000C2971ED6B',
                            CurrentStage = 11
                            WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1

                            INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                            VALUES
                            (P_ProcessID, 12, CURRENT_TIMESTAMP, 'B63A98CB202211F08A98000C2971ED6B', '8595DB2A59DC11F09F7300FFAA1F4FDA', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');

                        END;
                        ELSE
                        BEGIN
                        END;
                        END IF;

                        SELECT sts, (CASE WHEN V_EIDPath IS NULL THEN 'Emirates ID application saved sucessfully'
                        ELSE CONCAT('Emirates ID application ', LOWER(msg)) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid
                        FROM StatusMessage as s WHERE sm_ID = 2;
                        COMMIT;

                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
    END;
    END IF;

    -- Exception block moved to the end of the main BEGIN...END block as required by PL/pgSQL syntax
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            "ErrMsg" := 'No data found';
            OPEN cur FOR
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
            INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
            VALUES ('Insert_Pre_EmiratesID', "ErrMsg");

            OPEN cur FOR
            SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
            FROM StatusMessage as s
            WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_insurance(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_primaryclient_uuid character varying, IN p_client_uuid character varying, IN p_insuranceno character varying, IN p_insurancepolicy character varying, IN p_insuranceemid character varying, IN p_dha_id character varying, IN p_category character varying, IN p_issuedate character varying, IN p_expirydate character varying, IN p_insurancedocpath character varying, IN p_insurance_rawdata text, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

 DECLARE 
	V_OrgID                                 BIGINT;
 	V_PIS_ID                               INT;
 	V_IsDLSkip                             INT;
    V_SponsorType                       INT;
    V_SessionID                         VARCHAR(50);
    V_EmpID                                     VARCHAR(50);
    V_Process_UUID                      VARCHAR(50);
    V_OEIDNo                            VARCHAR(50);
 	V_Dept_UUID                            VARCHAR(50);
    V_InsuranceNo                       VARCHAR(50);
    "ErrMsg" TEXT; -- Declared "ErrMsg"
    v_handler_invoked TEXT;

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Changed COALESCE(V_OrgID, '') <> '' for BIGINT type
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID, Process_UUID, OEIDNo, IsDLSkip
                INTO V_SessionID, V_Process_UUID, V_OEIDNo, V_IsDLSkip
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT (CASE WHEN SponsorType = 'FREELANCE_VISA' THEN 1 ELSE 0 END)
                INTO V_SponsorType
                                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                                SELECT InsuranceNo INTO V_InsuranceNo
                FROM Pre_Insurance WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Insurance' LIMIT 1; -- Added LIMIT 1 for safety

                                IF (COALESCE(V_SessionID, '') <> '') THEN
                                BEGIN
                                        IF ((COALESCE(V_OEIDNo, '') <> '') OR (V_SponsorType = 1)) THEN
                                        BEGIN
                                                IF (COALESCE(P_InsuranceNo, '') <> '')
                                                        AND NOT EXISTS (SELECT 'X' FROM Pre_Insurance WHERE ProcessID <> P_ProcessID
                                                                                                                       AND InsuranceNo = P_InsuranceNo LIMIT 1) THEN
                                                BEGIN
                                                        SELECT EmpID INTO V_EmpID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                                                        IF EXISTS(SELECT 'X' FROM Pre_Insurance WHERE InsuranceNo = P_InsuranceNo
                                                                                        AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A' LIMIT 1) THEN
                                                        BEGIN
                                                                IF EXISTS(SELECT 'X' FROM Pre_Insurance WHERE InsuranceNo = P_InsuranceNo AND RowStatus = 'A' LIMIT 1) THEN
                                                                BEGIN
                                                                        SELECT 400 AS sts, 'Insurance Number already exists' AS msg;
                                                                END;
                                                                ELSE
                                                                BEGIN
                                                                        SELECT 400 AS sts, 'This Insurance Number already assigned to another Process' AS msg;
                                                                END;
                                                                END IF;
                                                        END;
                                                        ELSE IF EXISTS(SELECT 'X' FROM Insurance WHERE InsuranceNo = P_InsuranceNo
                                                                                                AND EmpID <> COALESCE(V_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
                                                        BEGIN
                                                                IF EXISTS(SELECT 'X' FROM Insurance WHERE InsuranceNo = P_InsuranceNo AND RowStatus = 'A' LIMIT 1) THEN
                                                                BEGIN
                                                                        SELECT 400 AS sts, 'Insurance Number already exists in Employee Master' AS msg;
                                                                END;
                                                                ELSE
                                                                BEGIN
                                                                        SELECT 400 AS sts, 'This Insurance Number already assigned to another Employee in Employee Master' AS msg;
                                                                END;
                                                                END IF;
                                                        END;
                                                        ELSE
                            BEGIN

                                                                IF NOT EXISTS (SELECT 'X' FROM Pre_Insurance WHERE ProcessID = P_ProcessID LIMIT 1) THEN
                                                                BEGIN
                                                                        INSERT INTO Pre_Insurance(Process_UUID, ProcessID, InsuranceNo, InsurancePolicy, InsuranceEMID,
                                                                        DHA_ID, Category, IssueDate, ExpiryDate, InsuranceDocPath, Insurance_RawData,
                                                                        OrgID, CreatedBy, Created, RowStatus, Stage_UUID, CurrentStage, SessionID)
                                                                        VALUES
                                                                        (V_Process_UUID, P_ProcessID, P_InsuranceNo, P_InsurancePolicy, P_InsuranceEMID,
                                                                        P_DHA_ID, P_Category, P_IssueDate, P_ExpiryDate, P_InsuranceDocPath, P_Insurance_RawData,
                                                                        P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A', 'A8D7015B72C211F096A2000C2971ED6B', 1, V_SessionID);

                                                                        UPDATE Pre_VisaDetails
                                                                        SET
                                                                        PrimaryClient_UUID      = P_PrimaryClient_UUID,
                                                                        Client_UUID                     = P_Client_UUID
                                                                        WHERE ProcessID = P_ProcessID;

                                                                        IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 1 AND
                                                                                        Dept_UUID = 'B63AA2BA202211F08A98000C2971ED6B' AND ProcessID = P_ProcessID LIMIT 1) THEN
                                                                        BEGIN
                                                                                INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, Dept_UUID,
                                                                                Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                                                                VALUES
                                                                                (P_ProcessID, 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'B63AA2BA202211F08A98000C2971ED6B',
                                                                                'A8D7015B72C211F096A2000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                                                        END;
                                                                        END IF;
                                                                END;
                                                                ELSE
                                                                BEGIN

                                                                        UPDATE Pre_Insurance
                                                                        SET
                                                                        InsuranceNo                     = P_InsuranceNo,
                                                                        InsurancePolicy         = P_InsurancePolicy,
                                                                        InsuranceEMID           = P_InsuranceEMID,
                                                                        DHA_ID                          = P_DHA_ID,
                                                                        Category                        = P_Category,
                                                                        IssueDate                       = P_IssueDate,
                                                                        ExpiryDate                      = P_ExpiryDate,
                                                                        InsuranceDocPath        = P_InsuranceDocPath,
                                                                        Insurance_RawData       = P_Insurance_RawData,
                                                                        Updated                         = CURRENT_TIMESTAMP,
                                                                        UpdatedBy                       = P_LoginID
                                                                        WHERE ProcessID = P_ProcessID;

                                                                        UPDATE Pre_VisaDetails
                                                                        SET
                                                                        PrimaryClient_UUID      = P_PrimaryClient_UUID,
                                                                        Client_UUID                     = P_Client_UUID
                                                                        WHERE ProcessID = P_ProcessID;

                                                                        UPDATE Pre_VisaDetails_Duration
                                                                        SET
                                                                        EndTime         = CURRENT_TIMESTAMP,
                                                                        Updated         = CURRENT_TIMESTAMP,
                                                                        UpdatedBy       = P_LoginID
                                                                        WHERE ProcessID = P_ProcessID AND Stage_UUID = 'A8D7015B72C211F096A2000C2971ED6B'; -- Removed LIMIT 1
                                                                END;
                                                                END IF;

                                                                SELECT PIS_ID INTO V_PIS_ID
                                                                FROM Pre_Insurance WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                                                                SELECT sts, (CASE WHEN V_InsuranceNo IS NULL THEN 'Insurance details saved sucessfully' -- Fixed double quotes to single quotes
                                                                ELSE 'Insurance details updated sucessfully' END) msg, V_PIS_ID AS pis_autoincr,
                                                                P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
--                                                                COMMIT;

                            END;
                            END IF;
                            END IF;
                                                END;
                        ELSE
                        BEGIN
                                                        SELECT sts, CONCAT('Insurance Number ', msg) AS msg FROM StatusMessage as s WHERE sm_ID = 4;
                        END;
                        END IF;

                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                                        END;
                                        END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

EXCEPTION -- EXCEPTION block moved to the end of the main BEGIN block

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_Insurance', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_medical_details(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_medicalpath character varying, IN p_medical_refno character varying, IN p_medical_issuedate character varying, IN p_medical_rawdata text, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    V_OrgID BIGINT;
    V_PVD_ID INT;
    V_SessionID VARCHAR(50);
    V_Category VARCHAR(50);
    V_MedicalPath VARCHAR(300);
    V_ChangeStsPath VARCHAR(300);
    V_EVisaPath VARCHAR(300);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT;
BEGIN
    SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN
    BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgID) THEN
            BEGIN
                SELECT SessionID, PVD_ID, Category, ChangeStsPath, EVisaPath, MedicalPath
                INTO V_SessionID, V_PVD_ID, V_Category, V_ChangeStsPath, V_EVisaPath, V_MedicalPath
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                    IF ((V_Category = 'INSIDE' AND COALESCE(V_ChangeStsPath, '') <> '') OR (V_Category = 'OUTSIDE' AND COALESCE(V_EVisaPath, '') <> '')) THEN
                    BEGIN

                        UPDATE Pre_VisaDetails
                        SET
                        MedicalPath = P_MedicalPath,
                        Medical_RefNo = P_Medical_RefNo,
                        Medical_IssueDate = P_Medical_IssueDate,
                        Medical_RawData = P_Medical_RawData,
                        Updated = CURRENT_TIMESTAMP,
                        UpdatedBy = P_LoginID
                        WHERE ProcessID = P_ProcessID;

                        UPDATE Pre_VisaDetails_Duration
                        SET
                        EndTime = CURRENT_TIMESTAMP,
                        Updated = CURRENT_TIMESTAMP,
                        UpdatedBy = P_LoginID
                        WHERE StageValue = 9 AND ProcessID = P_ProcessID;

                        IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 10 AND ProcessID = P_ProcessID LIMIT 1) THEN
                        BEGIN

                            UPDATE Pre_VisaDetails
                            SET
                            Stage_UUID = '8EE4247728E311F0AFA9000C2971ED6B',
                            CurrentStage = 9
                            WHERE ProcessID = P_ProcessID;

                            INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                            VALUES
                            (P_ProcessID, 10, CURRENT_TIMESTAMP, 'B63A98CB202211F08A98000C2971ED6B', '8EE4253828E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A'),
                            (P_ProcessID, 11, CURRENT_TIMESTAMP, 'B63A98CB202211F0AFA9000C2971ED6B', '8EE425FD28E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                        END;
                        END IF;

                        SELECT sts, (CASE WHEN V_MedicalPath IS NULL THEN 'Medical application saved sucessfully'
                        ELSE 'Medical application ' || LOWER(msg) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid
                        FROM StatusMessage as s WHERE sm_ID = 2;
--                        COMMIT;

                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
    END;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Pre_Medical_Details', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_mohre(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_mohrestatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

declare 
	v_orgid                         bigint;
    v_sessionid                 varchar(50);
    v_mohrestatus               varchar(50);
    v_sponsortype               varchar(50);
    v_updated                   varchar(50);
    v_pvd_id                    bigint;
    v_rejectedcount             int;
    v_flag                              int;
    v_endtime                   varchar(50);
    v_handler_invoked text;
    "ErrMsg" text; -- declare "ErrMsg" for error handling

begin

        select orgid into v_orgid from userdetail where userid = p_loginid limit 1;

        if (v_orgid is not null) then
        begin
                if exists(select 'x' from orgdetail where orgid = p_orgid limit 1) then
                begin
                        if (v_orgid = p_orgid) then
                        begin
                                select sessionid, mohrestatus, sponsortype, pvd_id
				                into v_sessionid, v_mohrestatus, v_sponsortype, v_pvd_id
				                from pre_visadetails where processid = p_processid and orgid = p_orgid limit 1;

                                select updated, endtime, rejectedcount into v_updated, v_endtime, v_rejectedcount
				                from pre_visadetails_duration
				                where stagevalue = 2 and processid = p_processid and orgid = p_orgid limit 1;

				                if (v_sessionid is not null) then
				                begin
                                        if (v_sponsortype not in ('align', 'synergy')) then
                                        begin
                                                if (v_mohrestatus = 1) then
                        						begin
                                                        if (p_mohrestatus = 2 or p_mohrestatus = 3) then
                            							begin
                                                                open cur for select s.sts, s.msg INTO sts, msg from statusmessage where sm_id = 73;
                            							end;
                            							else
                            							begin
                                                                v_flag := 1;
                            							end;
                            							end if;
                                                end;
                                                else
                                                begin
                                                        v_flag := 1;
                                                end;
                                                end if;

						                        if (v_flag = 1) then
						                        begin
						                            if exists (select 'x' from pre_visadetails_duration where stagevalue = 2 and processid = p_processid limit 1) then
						                                                        begin
						
						                                                                update pre_visadetails
						                                                                set
						                                                                mohrestatus     = p_mohrestatus,
						                                                                updated                 = current_timestamp,
						                                                                updatedby               = p_loginid
						                                                                where processid = p_processid; -- removed limit 1
						
						                                                                update pre_visadetails_duration
						                                                                set
						                                                                rejectedcount           =       case when p_mohrestatus = 3 then rejectedcount + 1
						                                                                                                                when p_mohrestatus = 3 then rejectedcount + 1
						                                                                                                                else rejectedcount end,
						                                                                lastrejectedtime        =       case when p_mohrestatus = 3 then current_timestamp
						                                                                                                                else lastrejectedtime end,
						                                                                endtime                         =       case when p_mohrestatus = 1 then current_timestamp
						                                                                                                                else endtime end,
						                                                                updated                         =       current_timestamp,
						                                                                updatedby                       =       p_loginid
						                                                                where stagevalue = 2 and processid = p_processid;
						
						                                                                if (p_mohrestatus = 1) then
						                                                                begin
						
						                                                                        update pre_visadetails
						                                                                        set
						                                                                        stage_uuid              = '8ee4207128e311f0afa9000c2971ed6b',
						                                                                        currentstage    = 2
						                                                                        where processid = p_processid; -- removed limit 1
						
						                                                                        update pre_visadetails_duration
						                                                                        set
						                                                                        endtime                         =       current_timestamp,
						                                                                        updated                         =       current_timestamp,
						                                                                        updatedby                       =       p_loginid
						                                                                        where stagevalue = 2 and processid = p_processid and orgid = p_orgid;
						
						                                                                        if not exists (select 'x' from pre_visadetails_duration where stagevalue = 3 and processid = p_processid and orgid = p_orgid limit 1) then
						                                                                        begin
						                                                                                insert into pre_visadetails_duration(processid, stagevalue, starttime, dept_uuid, stage_uuid,
						                                                                                orgid, createdby, created, rowstatus)
						                                                                                values
						                                                                                (p_processid, 3, current_timestamp, 'b63a98cb202211f08a98000c2971ed6b', '8d60dd652dd611f0afa9000c2971ed6b',
						                                                                                p_orgid, p_loginid, current_timestamp, 'a');
						                                                                        end;
						                                                                        end if;
						                                                                end;
						                                                                end if;
						
						                                                                open cur for select sts, (case when p_mohrestatus = 1 then 'mohre verification accepted sucessfully'
						                                                                when p_mohrestatus = 3 then 'mohre verification rejected successfully'
						                                when p_mohrestatus = 2 and v_endtime is null and v_rejectedcount = 0 then 'mohre verification saved successfully'
						                                else concat('mohre verification ', lower(msg)) end) msg,
						                                v_pvd_id as pvd_autoincr, p_processid as processid
						                                                                from statusmessage where sm_id = 2;
						                                                                commit;
						
                                                end;
                                                else
                                                begin
                                                        open cur for select s.sts, s.msg INTO sts, msg from statusmessage where sm_id = 123;
                                                end;
                                                end if;
                                                end;
                        				end if;
                                        end;
                                        else
                                        begin
                                                open cur for select s.sts, s.msg INTO sts, msg from statusmessage where sm_id = 67;
                                        end;
                                        end if;

                                end;
                                else
                                begin
                                        open cur for select s.sts, s.msg INTO sts, msg from statusmessage where sm_id = 123;
                                end;
                                end if;
                        end;
                        else
                        begin
                                open cur for select s.sts, s.msg INTO sts, msg from statusmessage where sm_id = 19;
                        end;
                        end if;
                end;
                else
                begin
                        open cur for select s.sts, s.msg INTO sts, msg from statusmessage where sm_id = 20;
                end;
                end if;
        end;
        else
        begin
                open cur for select s.sts, s.msg INTO sts, msg from statusmessage where sm_id = 5;
        end;
        end if;

exception
    when no_data_found then
        "ErrMsg" := 'no data found';
        open cur for
        select s.sts, s.msg INTO sts, msg from statusmessage where sm_id = 11;

    when others then
        get stacked diagnostics "ErrMsg" = message_text;
        insert into errormsg (storedprocedurename, error_msg)
        values ('insert_pre_mohre', "ErrMsg");

        open cur for
        select s.sts, s.msg INTO sts, msg, "ErrMsg" as errmsg
        from statusmessage
        where sm_id = 11;

end;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_mol_details(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_molno character varying, IN p_molstpath character varying, IN p_molmbpath character varying, IN p_mol_issuedate character varying, IN p_mol_receiveddate character varying, IN p_molstatus integer, IN p_mol_rawdata text, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE V_OrgID                 BIGINT;
    V_SessionID                 VARCHAR(50);
    V_MOLStatus                 VARCHAR(50);
    V_PVD_ID                    BIGINT;
    V_MOHREStatus               VARCHAR(50);
    V_PACTDate                  VARCHAR(50);
    V_SponsorType               VARCHAR(50);
    V_Flag                              INT;
    V_MOLNo                             VARCHAR(50);
    V_Updated                   VARCHAR(50);
    V_EndTime                   VARCHAR(50);
    V_RejectedCount             INT;
    "ErrMsg"                  		TEXT; -- Declared "ErrMsg" for exception handling

BEGIN


        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Changed COALESCE(V_OrgID, '') <> '' to V_OrgID IS NOT NULL
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN

                                SELECT SessionID, MOHREStatus, PACTDate, MOLStatus, MOLNo, PVD_ID, SponsorType
				                INTO V_SessionID, V_MOHREStatus, V_PACTDate, V_MOLStatus, V_MOLNo, V_PVD_ID, V_SponsorType
				                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                                SELECT Updated, EndTime, RejectedCount INTO V_Updated, V_EndTime, V_RejectedCount
                				FROM Pre_VisaDetails_Duration
                                WHERE StageValue = 4 AND ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

				                IF (V_SessionID IS NOT NULL) THEN -- Changed COALESCE(V_SessionID, '') <> '' to V_SessionID IS NOT NULL
				                BEGIN
                                        IF (V_SponsorType NOT IN ('ALIGN', 'SYNERGY')) THEN
                                        BEGIN
                                                IF (V_MOHREStatus = '1') THEN -- Changed to string literal '1' for VARCHAR comparison
                                                BEGIN
                                                        IF (V_PACTDate IS NOT NULL) THEN -- Changed COALESCE(V_PACTDate, '') <> '' to V_PACTDate IS NOT NULL
                                                        BEGIN
                                                                IF (V_MOLStatus = '1') THEN -- Changed to string literal '1' for VARCHAR comparison
                                                                BEGIN
                                                                        IF (P_MOLStatus = 2 OR P_MOLStatus = 3) THEN
                                                                        BEGIN
                                                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 117;
                                                                        END;
                                                                        ELSE
                                                                        BEGIN
                                                                                V_Flag := 1;
                                                                        END;
                                                                        END IF;
                                                                END;
                                                                ELSE
                                                                BEGIN
                                                                        V_Flag := 1;
                                                                END;
                                                                END IF;

                                                                IF (V_Flag = 1) THEN
                                                                BEGIN
                                                                        IF EXISTS (SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 3 AND ProcessID = P_ProcessID LIMIT 1) THEN
                                                                        BEGIN

                                                                                UPDATE Pre_VisaDetails
                                                                                SET
                                                                                MOLNo                           =      P_MOLNo,
                                                                                MOLSTPath                       =      P_MOLSTPath,
                                                                                MOLMBPath                       =      P_MOLMBPath,
                                                                                MOL_IssueDate           =       P_MOL_IssueDate,
                                                                                MOL_ReceivedDate        =       P_MOL_ReceivedDate,
                                                                                MOLStatus                       =      P_MOLStatus,
                                                                                MOL_RawData                     =      P_MOL_RawData,
                                                                                Updated                         =      CURRENT_TIMESTAMP,
                                                                                UpdatedBy                       =      P_LoginID
                                                                                WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1

                                                                                UPDATE Pre_VisaDetails_Duration
                                                                                SET
                                                                                RejectedCount           =       CASE WHEN P_MOLStatus = 3 THEN RejectedCount + 1
                                                                                                                       ELSE RejectedCount END,
                                                                                LastRejectedTime        =       CASE WHEN P_MOLStatus = 3 THEN CURRENT_TIMESTAMP
                                                                                                                       ELSE LastRejectedTime END,
                                                                                EndTime                         =      CASE WHEN P_MOLStatus = 1 THEN CURRENT_TIMESTAMP
                                                                                                                       ELSE EndTime END,
                                                                                Updated                         =      CURRENT_TIMESTAMP,
                                                                                UpdatedBy                       =      P_LoginID
                                                                                WHERE StageValue = 4 AND ProcessID = P_ProcessID;

                                                                                IF (P_MOLStatus = 1) THEN
                                                                                BEGIN

                                                                                        UPDATE Pre_VisaDetails
                                                                                        SET
                                                                                        Stage_UUID              = '8EE4222A28E311F0AFA9000C2971ED6B',
                                                                                        CurrentStage    = 4,
                                                                                        Updated                 = CURRENT_TIMESTAMP,
                                                                                        UpdatedBy               = P_LoginID
                                                                                        WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1

                                                                                        UPDATE Pre_VisaDetails_Duration
                                                                                        SET
                                                                                        EndTime                        =        CURRENT_TIMESTAMP,
                                                                                        Updated                        =        CURRENT_TIMESTAMP,
                                                                                        UpdatedBy                      =        P_LoginID
                                                                                        WHERE StageValue = 4 AND ProcessID = P_ProcessID;

                                                                                        IF NOT EXISTS (SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 5 AND ProcessID = P_ProcessID LIMIT 1) THEN
                                                                                        BEGIN
                                                                                                INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID,
                                                                                                OrgID, CreatedBy, Created, RowStatus)
                                                                                                VALUES
                                                                                                (P_ProcessID, 5, CURRENT_TIMESTAMP, 'B63A98CB202211F08A98000C2971ED6B', '811BC87D2DD611F0AFA9000C2971ED6B',
                                                                                                P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                                                                        END;
                                                                                        END IF;
                                                                                END;
                                                                                END IF;

                                                                                SELECT sts, (CASE WHEN P_MOLStatus = 1 THEN 'MOL status accepted sucessfully'
                                                                                WHEN P_MOLStatus = 3 THEN 'MOL status rejected successfully'
                                                                                WHEN P_MOLStatus = 2 AND V_EndTime IS NULL AND V_RejectedCount = 0 THEN 'MOL verification saved successfully'
                                        ELSE CONCAT('MOL status ', LOWER(msg)) END) msg,
                                                                                V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid
                                                                                FROM StatusMessage as s WHERE sm_ID = 2;
                                                                                COMMIT;

                                                                        END;
                                                                        ELSE
                                                                        BEGIN
                                                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 69;
                                                                        END;
                                                                        END IF;
                                                                END;
                                                                END IF;
                                                                END;
                                                                ELSE
                                                                BEGIN
                                                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                                                                END;
                                                                END IF;
                                                END;
                                                ELSE
                                                BEGIN
                                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 66;
                                                END;
                                                END IF;
                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 67;
                                        END;
                    					END IF;

                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

EXCEPTION -- Exception block moved to the end of the main BEGIN...END block

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_MOL_Details', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_operations(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_primaryclient_uuid character varying, IN p_client_uuid character varying, IN p_processheadid character varying, IN p_operationdate character varying, IN p_comments character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE 
	V_OrgID                                 BIGINT;
    V_POP_ID                            INT;
    V_IsDLSkip                          INT;
    V_SponsorType                       INT;
    V_SessionID                         VARCHAR(50);
    V_Process_UUID                      VARCHAR(50);
    V_OEIDNo                            VARCHAR(50);
    V_Dept_UUID                         VARCHAR(50);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declared "ErrMsg" for use in EXCEPTION block

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Fix: Changed COALESCE(V_OrgID, '') <> '' to V_OrgID IS NOT NULL for BIGINT type
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID, Process_UUID, OEIDNo, IsDLSkip
                INTO V_SessionID, V_Process_UUID, V_OEIDNo, V_IsDLSkip
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT (CASE WHEN SponsorType = 'FREELANCE_VISA' THEN 1 ELSE 0 END) INTO V_SponsorType
                                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                SELECT Dept_UUID INTO V_Dept_UUID FROM Pre_DepartmentDetails WHERE DeptName = 'Operations';



                                IF (COALESCE(V_SessionID, '') <> '') THEN
                                BEGIN
                                        IF ((COALESCE(V_OEIDNo, '') <> '') OR (V_SponsorType = 1)) THEN
                                        BEGIN

                                                IF NOT EXISTS (SELECT 'X' FROM Pre_Operations WHERE ProcessID = P_ProcessID LIMIT 1) THEN
                                                BEGIN
                                                        INSERT INTO Pre_Operations(Process_UUID, ProcessID, PrimaryClient_UUID, Client_UUID,
                                                        ProcessHeadID, OperationDate, Comments, OrgID, CreatedBy, Created, RowStatus,
                                                        Stage_UUID, CurrentStage, SessionID)
                                                        VALUES
                                                        (V_Process_UUID, P_ProcessID,  P_PrimaryClient_UUID, P_Client_UUID,
                                                        P_ProcessHeadID, P_OperationDate, P_Comments, P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A',
                                                        '63601CAA7C0211F0AF81000C2971ED6B', 1, V_SessionID);

                                                        UPDATE Pre_VisaDetails
                                                        SET
                                                        PrimaryClient_UUID      = P_PrimaryClient_UUID,
                                                        Client_UUID                     = P_Client_UUID
                                                        WHERE ProcessID = P_ProcessID;

                                                        IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE Dept_UUID = V_Dept_UUID
                                                                                                                AND StageValue = 1 AND ProcessID = P_ProcessID LIMIT 1) THEN
                                                        BEGIN
                                                                INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, EndTime, Dept_UUID,
                                                                Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                                                VALUES
                                                                (P_ProcessID, 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, V_Dept_UUID, '63601CAA7C0211F0AF81000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                                        END;
                                                        END IF;
                                                END;
                                                ELSE
                                                BEGIN

                                                        UPDATE Pre_Operations
                                                        SET
                                                        PrimaryClient_UUID      = P_PrimaryClient_UUID,
                                                        Client_UUID             = P_Client_UUID,
                                                        ProcessHeadID           = P_ProcessHeadID,
                                                        OperationDate           = P_OperationDate,
                                                        Comments                        = P_Comments,
                                                        Updated                         = CURRENT_TIMESTAMP,
                                                        UpdatedBy                       = P_LoginID
                                                        WHERE ProcessID = P_ProcessID;

                                                        UPDATE Pre_VisaDetails
                                                        SET
                                                        PrimaryClient_UUID      = P_PrimaryClient_UUID,
                                                        Client_UUID                     = P_Client_UUID
                                                        WHERE ProcessID = P_ProcessID;

                                                        UPDATE Pre_VisaDetails_Duration
                                                        SET
                                                        EndTime         = CURRENT_TIMESTAMP,
                                                        Updated         = CURRENT_TIMESTAMP,
                                                        UpdatedBy       = P_LoginID
                                                        WHERE ProcessID = P_ProcessID AND Stage_UUID = '63601CAA7C0211F0AF81000C2971ED6B'; 
--														LIMIT 1;
                                                END;
                                                END IF;

                                                SELECT POP_ID INTO V_POP_ID
                                                FROM Pre_Operations WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                                                SELECT sts, (CASE WHEN P_OperationDate IS NOT NULL THEN 'Operations details saved sucessfully' -- Fix: Changed double quotes to single quotes
                                                ELSE 'Operations details not saved sucessfully' END) msg, V_POP_ID AS pdl_autoincr, -- Fix: Changed double quotes to single quotes
                                                P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
                                                COMMIT;

                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                                        END;
                                        END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

-- Fix: Moved EXCEPTION block to the end of the main BEGIN block
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        Open cur for
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Pre_Operations', "ErrMsg");

        Open cur for
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_operations_golive(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 				BIGINT;
    V_SessionID				VARCHAR(50);
    V_Process_UUID			VARCHAR(50);
    V_EmpID					VARCHAR(50);
    V_EmailID				VARCHAR(50);
    V_Pre_EmpID				VARCHAR(50);
    V_Emp_UUID				VARCHAR(50);
    V_OrgCode				VARCHAR(50);
    V_Personal_ContactNo	VARCHAR(50);
    V_Emergency_ContactNo	VARCHAR(50);
    V_DLStatus				VARCHAR(50);
    V_EDI_ODL_Number		VARCHAR(50);
    V_FND_DL_Number			VARCHAR(50);
    V_ECO_ODL_Number		VARCHAR(50);
    V_EC_UUID				VARCHAR(50);
    V_ES_UUID				VARCHAR(50);
    V_PassportNo			VARCHAR(50);
 	V_VisaID				VARCHAR(50);
 	V_OEIDNo				VARCHAR(50);
    V_DLExistNumber			VARCHAR(50);
    V_PassportName			VARCHAR(50);
    V_DOB					VARCHAR(50);
    V_InsuranceNo			VARCHAR(50);
    V_Flag					SMALLINT DEFAULT 0;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID, Process_UUID, EmpID, Email, TRIM(CONCAT_WS(' ', PassportName, NULLIF(Surname, ''))), 
                DOB, PassportNo, VisaID, OEIDNo, Personal_ContactNo, Emergency_ContactNo
                INTO V_SessionID, V_Process_UUID, V_Pre_EmpID, V_EmailID, V_PassportName, 
                V_DOB, V_PassportNo, V_VisaID, V_OEIDNo, V_Personal_ContactNo, V_Emergency_ContactNo
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                SELECT DLStatus, EDI_ODL_Number, FND_DL_Number, ECO_ODL_Number, DLExistNumber
                INTO V_DLStatus, V_EDI_ODL_Number, V_FND_DL_Number, V_ECO_ODL_Number, V_DLExistNumber
                FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                SELECT InsuranceNo INTO V_InsuranceNo FROM Pre_Insurance WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
				IF (COALESCE(V_SessionID, '') <> '') THEN
				BEGIN
					IF EXISTS (SELECT 'X' FROM Pre_Operations WHERE ProcessID = P_ProcessID AND OperationDate IS NOT NULL LIMIT 1) THEN
					BEGIN
						IF (COALESCE(V_Pre_EmpID, '') = '') THEN
						BEGIN
							IF EXISTS(SELECT 'X' FROM Employee WHERE SessionID = V_SessionID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 47;
							END;
							ELSE IF EXISTS(SELECT 'X' FROM Employee WHERE EmailID = V_EmailID AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'This EmailID already assigned to another Employee' AS msg;		
							END;
							ELSE IF EXISTS(SELECT 'X' FROM Passport WHERE PPNo = V_PassportNo
															AND PassportStatusType = 'N' AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'Passport already exists in Employee Master' AS msg;
							END;
							ELSE IF EXISTS(SELECT 'X' FROM Visa WHERE VisaID = V_VisaID AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT 400 AS sts, 'Visa already exists' AS msg;
							END;
							ELSE IF EXISTS(SELECT 'X' FROM Emirates WHERE EMID = V_OEIDNo AND RowStatus = 'A'  LIMIT 1) THEN
							BEGIN
								SELECT 400 AS sts, 'EmiratesID already exists' AS msg;									
							END;
							ELSE IF EXISTS(SELECT 'X' FROM DrivingLicense WHERE RowStatus = 'A' AND ((
                            COALESCE(V_EDI_ODL_Number, '') <> '' OR COALESCE(V_FND_DL_Number, '') <> '' OR
                            COALESCE(V_ECO_ODL_Number, '') <> '' OR COALESCE(V_DLExistNumber, '') <> '') 
                            AND DLNo = (CASE WHEN COALESCE(V_EDI_ODL_Number, '') <> ''  THEN V_EDI_ODL_Number
								WHEN COALESCE(V_FND_DL_Number, '') <> '' THEN V_FND_DL_Number 
								WHEN COALESCE(V_ECO_ODL_Number, '') <> '' THEN V_ECO_ODL_Number 
								WHEN COALESCE(V_DLExistNumber, '') <> '' THEN V_DLExistNumber ELSE NULL END)) LIMIT 1) THEN
							BEGIN
								SELECT 400 AS sts, 'Driving License already exists' AS msg;	
							END; 
							ELSE IF EXISTS(SELECT 'X' FROM Insurance WHERE InsuranceNo = V_InsuranceNo AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT 400 AS sts, 'Insurance already exists' AS msg;
							END;
							ELSE IF EXISTS(SELECT 'X' FROM Employee WHERE Personal_ContactNo = V_Personal_ContactNo AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 105;
							END;
							ELSE IF EXISTS(SELECT 'X' FROM Employee WHERE Emergency_ContactNo = V_Emergency_ContactNo AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN
								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 106;
							END;
							ELSE
							BEGIN
--								START TRANSACTION;
								IF NOT EXISTS(SELECT 'X' FROM Employee WHERE OrgID = P_OrgID AND 
												EmpID = COALESCE(V_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
								BEGIN
									V_Emp_UUID := UPPER(REPLACE(UUID(), '-', ''));
											
									SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;
									
									SELECT EmpID INTO V_EmpID FROM Employee WHERE OrgID = P_OrgID ORDER BY E_ID DESC LIMIT 1;
										
									IF (COALESCE(V_EmpID, '') = '') THEN
									BEGIN
										V_EmpID := CONCAT(V_OrgCode,'0000');
									END;
									END IF;
							
									V_EmpID := CASE 	WHEN CAST(SUBSTR(V_EmpID, -4) AS INT) < 9 THEN CONCAT(V_OrgCode,'000', SUBSTR(V_EmpID, -4)+1)
														WHEN CAST(SUBSTR(V_EmpID, -4) AS INT) < 99 THEN CONCAT(V_OrgCode,'00', SUBSTR(V_EmpID, -4)+1)
														WHEN CAST(SUBSTR(V_EmpID, -4) AS INT) < 999 THEN CONCAT(V_OrgCode,'0', SUBSTR(V_EmpID, -4)+1)
														WHEN CAST(SUBSTR(V_EmpID, -4) AS INT) < 9999 THEN CONCAT(V_OrgCode, SUBSTR(V_EmpID, -4)+1)  
													END;
		
									UPDATE Pre_VisaDetails
									SET EmpID = V_EmpID
									WHERE ProcessID = P_ProcessID;
                                    
									INSERT INTO Employee(Emp_UUID, EmpID, Ename, EmailID, Designation, DOB, Gender, 
                                    MaritalStatus, PermanentAddress, Nationality, Sponsor, Agency_SPOC, 
                                    PrimaryClient_UUID, Client_UUID, ProjectLiveDate, Personal_CountryCode, Personal_ContactNo, 
                                    ProcessHeadID, PassportCustody, PPCustodyReason, Emergency_CountryCode, Emergency_ContactNo, 
                                    Emergency_ContactName, Emergency_ContactRelation, Emergency_CntOtherRelation, 
                                    StatusCode, StatusSubCode, SessionID, OrgID, CreatedBy, Created, RowStatus)
									SELECT V_Emp_UUID, V_EmpID, V_PassportName, V.Email, 'RIDER', V_DOB, V.Gender, 
                                    V.MaritalStatus, V.Address, V.Nationality, V.SponsorType, V.Agency_Spoc, 
                                    V.PrimaryClient_UUID, V.Client_UUID, CURRENT_DATE, V.Personal_CountryCode,V. Personal_ContactNo, 
                                    PO.ProcessHeadID, V.PassportCustody, V.CustodyReason, V.Emergency_CountryCode, V.Emergency_ContactNo, 
                                    V.Emergency_ContactName, V.Emergency_ContactRelation, V.Emergency_CntOtherRelation, 
                                    CASE WHEN V.Client_UUID IS NOT NULL THEN 'LIVE' ELSE 'PIPELINE' END, 
                                    CASE WHEN V.Client_UUID IS NOT NULL THEN NULL ELSE 'No Client' END, 
                                    V.SessionID, P_OrgID, P_LoginID, NOW(3), 'A'
									FROM Pre_VisaDetails V
                                    LEFT JOIN Pre_Operations PO ON PO.ProcessID = V.ProcessID
									WHERE V.ProcessID = P_ProcessID;
									
									IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE OrgID = P_OrgID 
												AND ProcessID = P_ProcessID AND Client_UUID IS NOT NULL) THEN
									BEGIN
--										SQL_SAFE_UPDATES := 0;
										UPDATE Employee
										SET FirstWorkingDate = CURRENT_DATE
										WHERE EmpID = V_EmpID AND OrgID = P_OrgID;
										
										V_EC_UUID := UPPER(REPLACE(UUID(), '-', ''));
										
										INSERT INTO EmployeeClientDetails(EC_UUID, EmpID, PrimaryClient_UUID, Client_UUID, AssignDate, OrgID, CreatedBy)
										SELECT V_EC_UUID, V_EmpID, PrimaryClient_UUID, Client_UUID, CURRENT_DATE, P_OrgID, P_LoginID
										FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID LIMIT 1;
									
										V_ES_UUID := UPPER(REPLACE(UUID(), '-', ''));
									
										INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, 
										StartDate, EndDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
										VALUES
										(V_ES_UUID, V_EmpID, 'LIVE', NULL, CURRENT_DATE, NULL, NULL, NULL, P_OrgID, P_LoginID);
									END;
									ELSE
									BEGIN
										V_ES_UUID := UPPER(REPLACE(UUID(), '-', ''));
		
										INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, 
										StartDate, EndDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
										VALUES
										(V_ES_UUID, V_EmpID, 'PIPELINE', 'No Client', CURRENT_DATE, NULL, NULL, NULL, P_OrgID, P_LoginID);
									END;
									END IF;
									
									V_Flag := 1;
								END;
								ELSE 
								BEGIN
									SELECT 400 AS sts, 'Employee  already exists' AS msg;
								END;
								END IF;
								
								IF(V_Flag = 1) THEN
								BEGIN
									
									
									IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserName = V_EmailID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										UPDATE UserDetail
										SET	UserName = V_EmailID;
									END;
									END IF;
								
									IF NOT EXISTS(SELECT 'X' FROM Passport WHERE SessionID = V_SessionID AND PassportStatusType = 'N' AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										INSERT INTO Passport(EmpID, PPNo, PName, RawData, IssueDate, ExpiryDate, PassportStatusType, 
                                        DOB, Address, Created, CreatedBy, OrgID, SessionID, ImagePath)
										SELECT V_EmpID, PassportNo, V_PassportName, Passport_RawData, Passport_IssueDate, Passport_ExpiryDate, 'N', 
                                        DOB, Address, NOW(3), P_LoginID, P_OrgID, V_SessionID, Passport_DocPath  	
										FROM Pre_VisaDetails
										WHERE ProcessID = P_ProcessID;
									END;
									END IF;
									
									IF EXISTS (SELECT 'X' FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND Passport_AddDocPath IS NOT NULL LIMIT 1) THEN
									BEGIN
--										DELETE FROM AdditionalDocuments WHERE SessionID = V_SessionID AND DocType = 'ADD_PASSPORT';
--				
--										INSERT INTO AdditionalDocuments (AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
--										SELECT UPPER(REPLACE(UUID(), '-', '')) AS AD_UUID, V_EmpID, 'ADD_PASSPORT' AS DocType, 
--                                        jt.DocPath, P_LoginID, P_OrgID, V_SessionID
--										FROM Pre_VisaDetails V
--										JOIN LATERAL( SELECT  (json_data->>')::VARCHAR(1000) AS DocPathFROM (SELECT JSONB_PATH_QUERY(V.Passport_AddDocPath::JSONB, '$[*]') json_data) t) AS jt
--                                        WHERE V.ProcessID = P_ProcessID;


										DELETE FROM AdditionalDocuments 
										WHERE SessionID = V_SessionID 
										AND DocType = 'ADD_PASSPORT';
										
										INSERT INTO AdditionalDocuments 
										(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
										SELECT 
										    upper(replace(gen_random_uuid()::text,'-','')) AS AD_UUID,
										    V_EmpID,
										    'ADD_PASSPORT' AS DocType,
										    jt.value AS DocPath,
										    P_LoginID,
										    P_OrgID,
										    V_SessionID
										FROM Pre_VisaDetails V
										CROSS JOIN LATERAL jsonb_array_elements_text(V.Passport_AddDocPath::jsonb) AS jt(value)
										WHERE V.ProcessID = P_ProcessID;
									END;
									ELSE
									BEGIN
										DELETE FROM AdditionalDocuments WHERE SessionID = V_SessionID AND DocType = 'ADD_PASSPORT';
									END;
									END IF;	
                                    
									IF NOT EXISTS(SELECT 'X' FROM Visa WHERE SessionID = V_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										INSERT INTO Visa(EmpID, VisaID, VName, RawData, IssueDate, ExpiryDate, 
										PPNo, UID, Sponsor, Profession, DOB, VisaStatus, VisaStatusDate,
										Created, CreatedBy, OrgID, SessionID, ImagePath)
										SELECT V_EmpID, VisaID, V_PassportName, Stamping_RawData, Stamping_IssueDate, Stamping_ExpiryDate, 
										Visa_PassportNumber, Visa_UID, Visa_Sponsor, Visa_Profession, V_DOB, 'ACTIVE', CURRENT_DATE,
                                        NOW(3), P_LoginID, P_OrgID, V_SessionID, StampingPath
										FROM Pre_VisaDetails
										WHERE ProcessID = P_ProcessID;							
									END;
									END IF;
                                    
									IF NOT EXISTS(SELECT 'X' FROM Emirates WHERE SessionID = V_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										INSERT INTO Emirates(EmpID, EMID, EMName, DOB, RawData, IssueDate, 
										ExpiryDate, Created, CreatedBy, OrgID, SessionID, ImagePath)
										SELECT V_EmpID, OEIDNo, V_PassportName, DOB, OEID_RawData, OEID_IssueDate, 
										OEID_ExpiryDate, NOW(3), P_LoginID, P_OrgID, V_SessionID, OEIDPath
										FROM Pre_VisaDetails
										WHERE ProcessID = P_ProcessID;
									END;
									END IF;
								
									IF NOT EXISTS(SELECT 'X' FROM DrivingLicense WHERE SessionID = V_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										IF (V_DLStatus = 'ISSUE_NEW_DRIVING_LICENSE') THEN
										BEGIN
											IF (COALESCE( V_EDI_ODL_Number, '') <> '' )  THEN
											BEGIN
												INSERT INTO DrivingLicense(EmpID, DLNo, DName, DOB, RawData, IssueDate,
												ExpiryDate, Created, CreatedBy, OrgID, SessionID, ImagePath)
												SELECT V_EmpID, EDI_ODL_Number, V_PassportName, V_DOB, EDI_ODL_RawData, EDI_ODL_IssueDate, 
												EDI_ODL_ExpiryDate, NOW(3), P_LoginID, P_OrgID, V_SessionID, EDI_ODLReceivePath
												FROM Pre_DrivingLicense DL
												WHERE ProcessID = P_ProcessID;
											END;
											ELSE IF (COALESCE(V_FND_DL_Number, '') <> '' )  THEN
											BEGIN
												INSERT INTO DrivingLicense(EmpID, DLNo, DName, DOB, RawData, IssueDate,
												ExpiryDate, Created, CreatedBy, OrgID, SessionID, ImagePath)
												SELECT V_EmpID, FND_DL_Number, V_PassportName, V_DOB, FND_DL_RawData, FND_DL_IssueDate, 
												FND_DL_ExpiryDate, NOW(3), P_LoginID, P_OrgID, V_SessionID, FND_DLPath
												FROM Pre_DrivingLicense
												WHERE ProcessID = P_ProcessID;
											END;
											ELSE IF (COALESCE(V_ECO_ODL_Number, '') <> '' )  THEN
											BEGIN
												INSERT INTO DrivingLicense(EmpID, DLNo, DName, DOB, RawData, IssueDate,
												ExpiryDate, Created, CreatedBy, OrgID, SessionID, ImagePath)
												SELECT V_EmpID, ECO_ODL_Number, V_PassportName, V_DOB, ECO_ODL_RawData, ECO_ODL_IssueDate, 
												ECO_ODL_ExpiryDate, NOW(3), P_LoginID, P_OrgID, V_SessionID, ECO_ODLReceivePath
												FROM Pre_DrivingLicense
												WHERE ProcessID = P_ProcessID;
											END;
											END IF;
											END IF;
											END IF;
										END;
										ELSE IF (V_DLStatus = 'EXISTING_DRIVING_LICENSE') THEN
										BEGIN
											INSERT INTO DrivingLicense(EmpID, DLNo, DName, DOB, RawData, 
                                            IssueDate, ExpiryDate, Created, CreatedBy, OrgID, SessionID, ImagePath)
											SELECT V_EmpID, DLExistNumber, V_PassportName, DLExistDOB, DLExistRawData, 
                                            DLExistIssueDate, DLExistExpiryDate, NOW(3), P_LoginID, P_OrgID, V_SessionID, DLExistImagePath
											FROM Pre_DrivingLicense
											WHERE ProcessID = P_ProcessID;
										END;
										END IF;
										END IF;
									END;
									END IF;
									
									IF NOT EXISTS(SELECT 'X' FROM Insurance WHERE SessionID = V_SessionID AND RowStatus = 'A' LIMIT 1) THEN
									BEGIN
										INSERT INTO Insurance(EmpID, InsuranceNo, IName, DOB, RawData, 
                                        InsurancePolicy, InsuranceEMID, DHA_ID, Category, IssueDate, ExpiryDate,
										Created, CreatedBy, OrgID, SessionID, ImagePath)
										SELECT V_EmpID, InsuranceNo, V_PassportName, V_DOB, Insurance_RawData, 
                                        InsurancePolicy, InsuranceEMID, DHA_ID, Category, IssueDate, ExpiryDate, 
										NOW(3), P_LoginID, P_OrgID, V_SessionID, InsuranceDocPath
										FROM Pre_Insurance
										WHERE ProcessID = P_ProcessID;
									END;
									END IF;
								END;
								END IF;
								
								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'CHANGE_STATUS', ChangeStsPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND ChangeStsPath IS NOT NULL;
                                    
								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'VISIT_VISA', Visit_VisaPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND Visit_VisaPath IS NOT NULL;

								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'EMIRATESID_APPLICATION', EIDPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND EIDPath IS NOT NULL;

								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'E_VISA', EVisaPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND EVisaPath IS NOT NULL;

								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'HOME_COUNTRY_DL', HomeCountryDLPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND HomeCountryDLPath IS NOT NULL;
								
								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'LOAN_PAPER', LoanPaperPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND LoanPaperPath IS NOT NULL;

								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'MEDICAL', MedicalPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND MedicalPath IS NOT NULL;

								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'MOL_MB', MOLMBPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND MOLMBPath IS NOT NULL;
								
								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'MOL_ST', MOLSTPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND MOLSTPath IS NOT NULL;

--								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
--								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'SIGNED_MOL', jt.SignMOL_DocPath, P_LoginID, P_OrgID, V_SessionID 
--								FROM Pre_VisaDetails V
--								JOIN LATERAL( SELECT  (json_data->>')::VARCHAR(255) AS SignMOL_DocPathFROM (SELECT JSONB_PATH_QUERY(V.SignMOL_DocPath::JSONB, "$[*]") json_data) t) jt 
--								WHERE V.ProcessID = P_ProcessID AND jt.SignMOL_DocPath IS NOT NULL;
--								
--								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
--								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'NATIONAL_ID', jt.NationalIDPath, P_LoginID, P_OrgID, V_SessionID 
--								FROM Pre_VisaDetails V
--								JOIN LATERAL( SELECT  (json_data->>')::VARCHAR(255) AS NationalIDPathFROM (SELECT JSONB_PATH_QUERY(V.NationalIDPath::JSONB, "$[*]") json_data) t) jt 
--								WHERE V.ProcessID = P_ProcessID AND jt.NationalIDPath IS NOT NULL;


								INSERT INTO AdditionalDocuments
								(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT 
								    upper(replace(gen_random_uuid()::text,'-','')),
								    V_EmpID,
								    'SIGNED_MOL',
								    jt.value,
								    P_LoginID,
								    P_OrgID,
								    V_SessionID
								FROM Pre_VisaDetails V
								CROSS JOIN LATERAL jsonb_array_elements_text(V.SignMOL_DocPath::jsonb) AS jt(value)
								WHERE V.ProcessID = P_ProcessID
								AND jt.value IS NOT NULL;
--								



								INSERT INTO AdditionalDocuments
								(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT 
								    upper(replace(gen_random_uuid()::text,'-','')),
								    V_EmpID,
								    'NATIONAL_ID',
								    jt.value,
								    P_LoginID,
								    P_OrgID,
								    V_SessionID
								FROM Pre_VisaDetails V
								CROSS JOIN LATERAL jsonb_array_elements_text(V.NationalIDPath::jsonb) AS jt(value)
								WHERE V.ProcessID = P_ProcessID
								AND jt.value IS NOT NULL;


								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'OFFER_LETTER', OfferLetterPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OfferLetterPath IS NOT NULL;
								
								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'PERSONAL_PHOTO', PersonalPhotoPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND PersonalPhotoPath IS NOT NULL;
								
								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'RTA_TEST_RESULT', RTATestPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND RTATestPath IS NOT NULL;
								
								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'TAWJEEH', TawjeehPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND TawjeehPath IS NOT NULL;
								
								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'MOI_INITIAL_PAYMENT', FND_MOIPaymentPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND FND_MOIPaymentPath IS NOT NULL;
								
								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'MOI_FINAL_PAYMENT', FND_MOIFinalPaymentPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND FND_MOIFinalPaymentPath IS NOT NULL;
								
								INSERT INTO AdditionalDocuments(AD_UUID, EmpID, DocType, DocPath, CreatedBy, OrgID, SessionID)
								SELECT UPPER(REPLACE(UUID(), '-','')), V_EmpID, 'CAPTAIN_SIGNATURE', FND_CaptainSignDocPath, P_LoginID, P_OrgID, V_SessionID 
								FROM Pre_DrivingLicense WHERE ProcessID = P_ProcessID AND FND_CaptainSignDocPath IS NOT NULL;

								SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 1;
								OPEN cur2 FOR SELECT V_EmpID AS employee_id, P_ProcessID AS pre_hiring_id, V_SessionID AS session_id;
--								COMMIT;
							
							END;
							END IF;
							END IF;
							END IF;
							END IF;
							END IF;
							END IF;
							END IF;
							END IF;
							END IF;
						END;
						ELSE
						BEGIN
							SELECT sts, 'Employee already exists for this ProcessID' AS msg FROM StatusMessage as s WHERE sm_ID = 34;	
						END;
						END IF;
						END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;	
					END;
					END IF;
				
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 123;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;
									

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_Operations_GoLive', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
            

								


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_original_eid(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_oeidno character varying, IN p_oeidpath character varying, IN p_oeid_issuedate character varying, IN p_oeid_expirydate character varying, IN p_oeid_rawdata text, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE V_OrgID BIGINT;
    V_PVD_ID INT;
    V_SessionID VARCHAR(50);
    V_EmpID VARCHAR(50);
    V_OEIDNo VARCHAR(50);
    V_StampingPath VARCHAR(300);
    V_StartTime VARCHAR(50);
    "ErrMsg" TEXT; -- Declared "ErrMsg" for exception messages

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID;

        IF (V_OrgID IS NOT NULL) THEN -- Corrected for BIGINT comparison
        BEGIN
                IF EXISTS(SELECT 1 FROM OrgDetail WHERE OrgID = P_OrgID) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID, PVD_ID, StampingPath, OEIDNo
                INTO V_SessionID, V_PVD_ID, V_StampingPath, V_OEIDNo
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID;

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                                        IF (COALESCE(V_StampingPath, '') <> '') THEN
                                        BEGIN
                                                SELECT EmpID INTO V_EmpID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID;

                                                IF EXISTS(SELECT 1 FROM Pre_VisaDetails WHERE OEIDNo = P_OEIDNo
                                                                                AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A') THEN
                                                BEGIN
                                                        IF EXISTS(SELECT 1 FROM Pre_VisaDetails WHERE OEIDNo = P_OEIDNo AND RowStatus = 'A') THEN
                                                        BEGIN
                                                                SELECT 400 AS sts, 'Emirates ID Number already exists' AS msg;
                                                        END;
                                                        ELSE
                                                        BEGIN
                                                                SELECT 400 AS sts, 'This Emirates ID Number already assigned to another Process' AS msg;
                                                        END;
                                                        END IF;
                                                END;
                                                ELSE IF EXISTS(SELECT 1 FROM Emirates WHERE EMID = P_OEIDNo
                                                                                AND EmpID <> COALESCE(V_EmpID, '') AND RowStatus = 'A') THEN
                                                BEGIN
                                                        IF EXISTS(SELECT 1 FROM Emirates WHERE EMID = P_OEIDNo AND RowStatus = 'A') THEN
                                                        BEGIN
                                                                SELECT 400 AS sts, 'Emirates ID Number already exists in Employee Master' AS msg;
                                                        END;
                                                        ELSE
                                                        BEGIN
                                                                SELECT 400 AS sts, 'This Emirates ID Number already assigned to another Employee in Employee Master' AS msg;
                                                        END;
                                                        END IF;
                                                END;
                                                ELSE
                        BEGIN

                                                        UPDATE Pre_VisaDetails
                                                        SET
                                                        OEIDNo                          = P_OEIDNo,
                                                        OEIDPath                        = P_OEIDPath,
                                                        OEID_IssueDate          = P_OEID_IssueDate,
                                                        OEID_ExpiryDate         = P_OEID_ExpiryDate,
                                                        OEID_RawData            = P_OEID_RawData,
                                                        Stage_UUID                      = '8EE4278B28E311F0AFA9000C2971ED6B',
                                                        CurrentStage            = 14,
                                                        Updated                         = CURRENT_TIMESTAMP,
                                                        UpdatedBy                       = P_LoginID
                                                        WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1 for PostgreSQL

                                                        UPDATE Pre_VisaDetails_Duration
                                                        SET
                                                        EndTime                 =       CURRENT_TIMESTAMP,
                                                        Updated                 =       CURRENT_TIMESTAMP,
                                                        UpdatedBy               =       P_LoginID
                                                        WHERE StageValue = 14 AND ProcessID = P_ProcessID;

                                                        SELECT sts, (CASE WHEN V_OEIDNo IS NULL THEN 'Original Emirates ID Received saved sucessfully'
                                                        ELSE CONCAT('Original Emirates ID Received ', LOWER(msg)) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid FROM StatusMessage as s WHERE sm_ID = 2;
                                                        COMMIT;

                        END;
                        END IF;
                        END IF;
                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                                        END;
                                        END IF;
                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

EXCEPTION
            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_Original_EID', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_passportcustody(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_passportcustody character varying, IN p_custodyreason character varying, IN p_custodydate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    V_OrgID BIGINT;
    V_PVD_ID INT;
    V_SessionID VARCHAR(50);
    V_EIDPath VARCHAR(300);
    V_PassportCustody VARCHAR(50);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT;
BEGIN
    SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN
    BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgID) THEN
            BEGIN
                SELECT SessionID, PVD_ID, EIDPath, PassportCustody
                INTO V_SessionID, V_PVD_ID, V_EIDPath, V_PassportCustody
                FROM Pre_VisaDetails
                WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                    IF (COALESCE(V_EIDPath, '') <> '') THEN
                    BEGIN
                        UPDATE Pre_VisaDetails
                        SET
                        PassportCustody = P_PassportCustody,
                        CustodyReason = P_CustodyReason,
                        CustodyDate = P_CustodyDate,
                        Updated = CURRENT_TIMESTAMP,
                        UpdatedBy = P_LoginID
                        WHERE ProcessID = P_ProcessID;

                        UPDATE Pre_VisaDetails_Duration
                        SET
                        EndTime = CURRENT_TIMESTAMP,
                        Updated = CURRENT_TIMESTAMP,
                        UpdatedBy = P_LoginID
                        WHERE StageValue = 12 AND ProcessID = P_ProcessID;

                        IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 13 AND ProcessID = P_ProcessID LIMIT 1) THEN
                        BEGIN
                            UPDATE Pre_VisaDetails
                            SET
                            Stage_UUID = '8595DB2A59DC11F09F7300FFAA1F4FDA',
                            CurrentStage = 12
                            WHERE ProcessID = P_ProcessID;

                            INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                            VALUES
                            (P_ProcessID, 13, CURRENT_TIMESTAMP, 'B63A98CB202211F08A98000C2971ED6B', '8EE426C828E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                        END;
                        ELSE
                        BEGIN
                        END;
                        END IF;

                        SELECT sts, (CASE WHEN V_PassportCustody IS NULL THEN 'Passport Custody saved sucessfully'
                        ELSE CONCAT('Passport Custody ', LOWER(msg)) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid
                        FROM StatusMessage as s WHERE sm_id = 2;
                        COMMIT;

                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 68;
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 64;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 20;
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 5;
    END;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Pre_PassportCustody', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_sent_to_pact(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_pactdate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

        DECLARE V_OrgID                 BIGINT;
    V_SessionID         VARCHAR(50);
    V_MOLStatus         VARCHAR(50);
    V_PVD_ID            BIGINT;
    V_MOHREStatus       VARCHAR(50);
    V_PACTDate          VARCHAR(50);
    V_ProcessID         VARCHAR(50);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declared "ErrMsg" for use in EXCEPTION block

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Fixed: COALESCE(V_OrgID, '') <> '' to V_OrgID IS NOT NULL for BIGINT
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID, MOHREStatus, PACTDate, PVD_ID
                INTO V_SessionID, V_MOHREStatus, V_PACTDate, V_PVD_ID
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                                        IF (V_MOHREStatus = '1') THEN -- Fixed: V_MOHREStatus = 1 to V_MOHREStatus = '1' for VARCHAR comparison
                                        BEGIN

                                                UPDATE Pre_VisaDetails
                                                SET
                                                PACTDate                = P_PACTDate,
                                                Updated                 = CURRENT_TIMESTAMP,
                                                UpdatedBy               = P_LoginID
                                                WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1 (not supported on UPDATE in PG)

                                                UPDATE Pre_VisaDetails_Duration
                                                SET
                                                EndTime                 =       CURRENT_TIMESTAMP,
                                                Updated                 =       CURRENT_TIMESTAMP,
                                                UpdatedBy               =       P_LoginID
                                                WHERE StageValue = 3 AND ProcessID = P_ProcessID;

                                                IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 4 AND ProcessID = P_ProcessID LIMIT 1) THEN
                                                BEGIN

                                                        UPDATE Pre_VisaDetails
                                                        SET
                                                        Stage_UUID              = '8D60DD652DD611F0AFA9000C2971ED6B',
                                                        CurrentStage    = 3
                                                        WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1 (not supported on UPDATE in PG)

                                                        INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                                        VALUES
                                                        (P_ProcessID, 4, CURRENT_TIMESTAMP, 'B63A98CB202211F08A98000C2971ED6B', '8EE4222A28E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                                END;
                                                END IF;

                                                SELECT sts, (CASE WHEN V_PACTDate IS NULL THEN 'Send to Process Team saved sucessfully'
						                        ELSE CONCAT('Send to Process Team ', LOWER(msg)) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid
						                        FROM StatusMessage as s WHERE sm_ID = 2;
--                                                COMMIT;

                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 67;
                                        END;
                                        END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

        EXCEPTION -- Moved EXCEPTION block to the end of the main BEGIN...END block

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_Sent_to_PACT', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_signed_mol_submission(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_signmol_docpath json, IN p_signmoldate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE 
	V_OrgID                         BIGINT;
    V_SessionID                 VARCHAR(50);
    V_PVD_ID                    INT;
    V_SignMOLDate               VARCHAR(50);
    V_MOLStatus                 VARCHAR(50);
    V_EDC_UUID                  VARCHAR(50);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declared "ErrMsg" for exception handling

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (COALESCE(V_OrgID, '') <> '') THEN
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID, PVD_ID, MOLStatus, SignMOLDate
                INTO V_SessionID, V_PVD_ID, V_MOLStatus, V_SignMOLDate
                FROM Pre_VisaDetails
                WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                                        IF (V_MOLStatus = 1) THEN
                                        BEGIN

                                                UPDATE Pre_VisaDetails
                                                SET
                                                SignMOL_DocPath         = P_SignMOL_DocPath,
                        						SignMOLDate                     = P_SignMOLDate,
                                                Updated                         = CURRENT_TIMESTAMP,
                                                UpdatedBy                       = P_LoginID
                                                WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1 (MySQL-specific)

                                                UPDATE Pre_VisaDetails_Duration
                                                SET
                                                EndTime                 =       CURRENT_TIMESTAMP,
                                                Updated                 =       CURRENT_TIMESTAMP,
                                                UpdatedBy               =       P_LoginID
                                                WHERE StageValue = 5 AND ProcessID = P_ProcessID;

                                                IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 6 AND ProcessID = P_ProcessID LIMIT 1) THEN
                                                BEGIN

                                                        UPDATE Pre_VisaDetails
                                                        SET
                                                        Stage_UUID              = '811BC87D2DD611F0AFA9000C2971ED6B',
                                                        CurrentStage    = 5
                                                        WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1 (MySQL-specific)

                                                        INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                                        VALUES
                                                        (P_ProcessID, 6, CURRENT_TIMESTAMP, 'B63A98CB202211F08A98000C2971ED6B', '8EE4230028E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                                END;
                                                END IF;

                                                SELECT sts, (CASE WHEN V_SignMOLDate IS NULL THEN 'Signed MOL submission saved sucessfully'
						                        ELSE CONCAT('Signed MOL submission ', LOWER(msg)) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid
						                        FROM StatusMessage as s WHERE sm_ID = 2;
--                                                COMMIT;

                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 69;
                                        END;
                                        END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

    EXCEPTION -- EXCEPTION block moved to the end of the main BEGIN...END block
            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_Signed_MOL_Submission', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_stamping_page(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_visaid character varying, IN p_visa_uid character varying, IN p_visa_profession character varying, IN p_visa_sponsor character varying, IN p_visa_passportnumber character varying, IN p_stamping_issuedate character varying, IN p_stamping_expirydate character varying, IN p_stampingpath character varying, IN p_stamping_rawdata text, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgID 			BIGINT;
 	V_PVD_ID 			INT;
    V_SessionID			VARCHAR(50);
    V_EmpID				VARCHAR(50);
    V_StampingPath		VARCHAR(300);
    V_PassportCustody	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;
BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN
			BEGIN    
				SELECT SessionID, PVD_ID, PassportCustody, StampingPath 
                INTO V_SessionID, V_PVD_ID, V_PassportCustody, V_StampingPath 
                FROM Pre_VisaDetails 
                WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;
				
                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
					IF (COALESCE(V_PassportCustody, '') <> '') THEN
					BEGIN
						SELECT EmpID INTO V_EmpID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

						IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE VisaID = P_VisaID
									AND ProcessID <> COALESCE(P_ProcessID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE VisaID = P_VisaID AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'Visa ID Number already exists' AS msg;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This Visa ID Number already assigned to another Process' AS msg;									
							END;
							END IF;
						END;
						ELSE IF EXISTS(SELECT 'X' FROM Visa WHERE VisaID = P_VisaID
										AND EmpID <> COALESCE(V_EmpID, '') AND RowStatus = 'A' LIMIT 1) THEN
						BEGIN 
							IF EXISTS(SELECT 'X' FROM Visa WHERE VisaID = P_VisaID AND RowStatus = 'A' LIMIT 1) THEN
							BEGIN 
								SELECT 400 AS sts, 'Visa ID Number already exists in Employee Master' AS msg;
							END;
							ELSE 
							BEGIN
								SELECT 400 AS sts, 'This Visa ID Number already assigned to another Employee in Employee Master' AS msg;									
							END;
							END IF;
						END;
						ELSE
                        BEGIN
--							START TRANSACTION;
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_VisaDetails
							SET 
							VisaID					= P_VisaID,
							Visa_UID				= P_Visa_UID,
							Visa_Profession			= P_Visa_Profession,
							Visa_Sponsor			= P_Visa_Sponsor,
							Visa_PassportNumber		= P_Visa_PassportNumber,
							Stamping_IssueDate		= P_Stamping_IssueDate,
							Stamping_ExpiryDate		= P_Stamping_ExpiryDate,
							StampingPath			= P_StampingPath,
							Stamping_RawData		= P_Stamping_RawData,
							Updated					= NOW(3),
							UpdatedBy				= P_LoginID
							WHERE ProcessID = P_ProcessID;
--							LIMIT 1;
							
--							SQL_SAFE_UPDATES := 0;
							UPDATE Pre_VisaDetails_Duration
							SET 
							EndTime 		= 	NOW(3),
							Updated			= 	NOW(3),
							UpdatedBy		= 	P_LoginID
							WHERE StageValue = 13 AND ProcessID = P_ProcessID;

							IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 14 AND ProcessID = P_ProcessID LIMIT 1) THEN
							BEGIN
--								SQL_SAFE_UPDATES := 0;
								UPDATE Pre_VisaDetails
								SET
								Stage_UUID		= '8EE426C828E311F0AFA9000C2971ED6B',
								CurrentStage	= 13
								WHERE ProcessID = P_ProcessID;
--								 LIMIT 1;
							
								INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
								VALUES
								(P_ProcessID, 14, NOW(3), 'B63A98CB202211F08A98000C2971ED6B', '8EE4278B28E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, NOW(3), 'A');
							END;
							END IF;
									
							SELECT sts, (CASE WHEN V_StampingPath IS NULL THEN 'Stamping page saved sucessfully' 
							ELSE CONCAT('Stamping page ', LOWER(msg)) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid 
							FROM StatusMessage as s WHERE sm_ID = 2;
							COMMIT;
						
                        END;
                        END IF;
                        END IF;
					END;
					ELSE 
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
	END;
	END IF;

	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_Stamping_Page', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_tawjeeh(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_tawjeehpath character varying, IN p_tawjeehdate character varying, IN p_tawjeehlocation character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE 
	V_OrgID                         BIGINT;
    V_SessionID                 VARCHAR(50);
    V_PVD_ID                    INT;
    V_TawjeehPath               VARCHAR(300);
    V_MedicalPath               VARCHAR(300);
    V_TawjeehDate               VARCHAR(50);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declared "ErrMsg" for use in EXCEPTION block

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Changed to check for NULL on BIGINT
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT SessionID, PVD_ID, MedicalPath, TawjeehDate, TawjeehPath
                INTO V_SessionID, V_PVD_ID, V_MedicalPath, V_TawjeehDate, V_TawjeehPath
                FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1;

                IF (COALESCE(V_SessionID, '') <> '') THEN
                BEGIN
                                        IF (COALESCE(V_MedicalPath, '') <> '') THEN
                                        BEGIN

                                                UPDATE Pre_VisaDetails
                                                SET
                                                TawjeehPath                     = P_TawjeehPath,
						                        TawjeehDate                     = P_TawjeehDate,
						                        TawjeehLocation         = P_TawjeehLocation,
                                                Updated                         = CURRENT_TIMESTAMP,
                                                UpdatedBy                       = P_LoginID
                                                WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1

                                                UPDATE Pre_VisaDetails_Duration
                                                SET
                                                EndTime                 =       CURRENT_TIMESTAMP,
                                                Updated                 =       CURRENT_TIMESTAMP,
                                                UpdatedBy               =       P_LoginID
                                                WHERE StageValue = 10 AND ProcessID = P_ProcessID;

                                                IF NOT EXISTS(SELECT 'X' FROM Pre_VisaDetails_Duration WHERE StageValue = 11 AND ProcessID = P_ProcessID LIMIT 1) THEN
                                                BEGIN

                                                        UPDATE Pre_VisaDetails
                                                        SET
                                                        Stage_UUID              = '8EE4253828E311F0AFA9000C2971ED6B',
                                                        CurrentStage    = 10
                                                        WHERE ProcessID = P_ProcessID; -- Removed LIMIT 1

                                                        INSERT INTO Pre_VisaDetails_Duration(ProcessID, StageValue, StartTime, Dept_UUID, Stage_UUID, OrgID, CreatedBy, Created, RowStatus)
                                                        VALUES
                                                        (P_ProcessID, 11, CURRENT_TIMESTAMP, 'B63A98CB202211F08A98000C2971ED6B', '8EE425FD28E311F0AFA9000C2971ED6B', P_OrgID, P_LoginID, CURRENT_TIMESTAMP, 'A');
                                                END;
                                                END IF;

                                                SELECT sts, (CASE WHEN V_TawjeehPath IS NULL THEN 'TAWJEEH submission saved sucessfully'
                        ELSE CONCAT('TAWJEEH submission ', LOWER(msg)) END) msg, V_PVD_ID AS pvd_autoincr, P_ProcessID AS processid
                        FROM StatusMessage as s WHERE sm_ID = 2;
                                                COMMIT;

                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 68;
                                        END;
                                        END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 64;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5;
        END;
        END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Pre_Tawjeeh', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_visa_leftstage(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_stage_uuid character varying, IN p_leftdate character varying, IN p_leftstatus character varying, IN p_leftstageimagepath character varying, IN p_remarks character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

    DECLARE
        V_OrgID BIGINT;
        v_handler_invoked TEXT;
        "ErrMsg" TEXT; -- Declared "ErrMsg" as it's used in the EXCEPTION block
    BEGIN

--        BEGIN -- Start of the main transaction block for error handling
            SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

            IF (V_OrgID IS NOT NULL) THEN -- Fixed type compatibility: COALESCE(BIGINT, '') <> '' replaced with V_OrgID IS NOT NULL
            BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                    IF (V_OrgID = P_OrgID) THEN
                    BEGIN
                        IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID AND OrgID = P_OrgID LIMIT 1) THEN
                        BEGIN

                            INSERT INTO Pre_LeftStageDetails(ProcessID, LeftStageID, LeftDate, LeftStatus, LeftStageImagePath, Remarks, Created, CreatedBy, OrgID)
                            VALUES
                            (P_ProcessID, P_Stage_UUID, P_LeftDate, P_LeftStatus, P_LeftStageImagePath, P_Remarks, CURRENT_TIMESTAMP, P_LoginID, P_OrgID);

                            UPDATE Pre_VisaDetails
                            SET
                            LeftStageID             = P_Stage_UUID,
                            LeftStageImagePath      = P_LeftStageImagePath,
                            Updated                 = CURRENT_TIMESTAMP,
                            UpdatedBy               = P_LoginID
                            WHERE ProcessID = P_ProcessID;

                            SELECT s.sts, s.msg INTO sts, msg, 1 AS is_left FROM StatusMessage as s WHERE sm_Id = 128;
--                            COMMIT;
                        END;
                        ELSE
                        BEGIN
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 123;
                        END;
                        END IF;
                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
            END;
            END IF;

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                -- Open cur for SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11; -- This line would be redundant if V_OrgID IS NULL path is handled, but keeping for direct translation from original exception block structure.
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg FROM StatusMessage as s WHERE sm_id = 11;
--                ROLLBACK; -- Added ROLLBACK for explicit transaction management on error

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Pre_Visa_LeftStage', "ErrMsg");

                OPEN cur FOR
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
--                ROLLBACK; -- Added ROLLBACK for explicit transaction management on error
--        END; -- End of the main transaction block
    END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_pre_visa_leftstage_resume(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, IN p_stage_uuid character varying, IN p_resumedate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

    DECLARE
        V_OrgID        BIGINT;
        V_LeftStageID  VARCHAR(50);
        "ErrMsg"             TEXT;

BEGIN

    SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN
    BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgID) THEN
            BEGIN
                IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID LIMIT 1) THEN
                BEGIN
                    IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE OrgID = P_OrgID
                                                                        AND ProcessID = P_ProcessID AND COALESCE(LeftStageID, '') <> '' LIMIT 1) THEN
                    BEGIN
                        IF EXISTS(SELECT 'X' FROM Pre_VisaDetails WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID AND COALESCE(LeftStageID, '') <> 'CANCELLATION' LIMIT 1) THEN
                        BEGIN

                            UPDATE Pre_LeftStageDetails
                            SET
                                ResumeDate  = P_ResumeDate,
                                Updated     = CURRENT_TIMESTAMP,
                                UpdatedBy   = P_LoginID
                            WHERE PLS_ID = (SELECT PLS_ID FROM Pre_LeftStageDetails
                                            WHERE ProcessID = P_ProcessID AND LeftStageID = P_Stage_UUID
                                            ORDER BY PLS_ID DESC
                                            LIMIT 1);

                            UPDATE Pre_VisaDetails
                            SET
                                LeftStageID  = NULL,
                                Updated      = CURRENT_TIMESTAMP,
                                UpdatedBy    = P_LoginID
                            WHERE ProcessID = P_ProcessID;

                            SELECT LeftStageID INTO V_LeftStageID FROM Pre_VisaDetails WHERE ProcessID = P_ProcessID;

                            SELECT s.sts, s.msg INTO sts, msg, 0 AS is_left FROM StatusMessage as s WHERE sm_Id = 129;
--                            COMMIT;
                        END;
                        ELSE
                        BEGIN
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 133;
                        END;
                        END IF;
                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 130;
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 123;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
    END;
    END IF;

EXCEPTION

        WHEN NO_DATA_FOUND THEN
            "ErrMsg" := 'No data found';
            Open cur for
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
            INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
            VALUES ('Insert_Pre_Visa_LeftStage_Resume', "ErrMsg");

            Open cur for
            SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
            FROM StatusMessage as s
            WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_primary_clientdetail(IN p_loginid character varying, IN p_orgid bigint, IN p_primaryclient_uuid character varying, IN p_clientname character varying, IN p_countrycode integer, IN p_contactnumber character varying, IN p_address character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE
                V_OrgID BIGINT;
                V_PrimaryClient_UUID    VARCHAR(50);
                "ErrMsg"                      TEXT; -- Declared "ErrMsg" to fix undeclared variable in EXCEPTION block
BEGIN

        SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Changed COALESCE(V_OrgID, '') <> '' to V_OrgID IS NOT NULL for BIGINT type
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgId) THEN
                        BEGIN
                                IF EXISTS(SELECT 'X' FROM PrimaryClientDetail WHERE ClientName = P_ClientName AND RowStatus = 'A'
                                                                AND PrimaryClient_UUID <> COALESCE(P_PrimaryClient_UUID, '') AND OrgID = P_OrgID LIMIT 1) THEN
                                BEGIN
                                        IF EXISTS(SELECT 'X' FROM PrimaryClientDetail WHERE ClientName = P_ClientName AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 83;
					                    END;
					                    ELSE
					                    BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 83; -- Consolidated cur2 to cur
					                    END;
					                    END IF;
                                END;
                                ELSE
                				BEGIN
                                        IF(COALESCE(P_PrimaryClient_UUID, '') = '') THEN
                                        BEGIN
                                                V_PrimaryClient_UUID := UPPER(REPLACE(gen_random_uuid()::TEXT, '-', '')); -- Replaced UUID() with gen_random_uuid()::TEXT

                                                INSERT INTO PrimaryClientDetail(PrimaryClient_UUID, ClientName, CountryCode, ContactNumber,
                                                Address, Created, CreatedBy, OrgID)
                                                VALUES
                                                (V_PrimaryClient_UUID, P_ClientName, P_CountryCode, P_ContactNumber,
                                                P_Address, CURRENT_TIMESTAMP, P_LoginID, P_OrgID);

                                                SELECT s.sts, s.msg INTO sts, msg, V_PrimaryClient_UUID AS primary_client_id FROM StatusMessage as s WHERE sm_id = 89; -- Consolidated cur3 to cur
                                        END;
                                        ELSE IF EXISTS(SELECT 'X' FROM PrimaryClientDetail WHERE PrimaryClient_UUID = P_PrimaryClient_UUID
                                                                                                                       AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
                                        BEGIN

                                                UPDATE PrimaryClientDetail
                                                SET
                                                ClientName              = P_ClientName,
                                                CountryCode             = P_CountryCode,
                                                ContactNumber   = P_ContactNumber,
                                                Address                 = P_Address,

                                                Updated                 = CURRENT_TIMESTAMP,
                                                UpdatedBy               = P_LoginID
                                                WHERE PrimaryClient_UUID = P_PrimaryClient_UUID;

                                                SELECT sts, CONCAT('Primary client ', Lower(msg)) AS msg, P_PrimaryClient_UUID AS primary_client_id FROM StatusMessage as s WHERE sm_id = 2; -- Consolidated cur4 to cur
                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 78; -- Consolidated cur5 to cur
                                        END;
                                        END IF;
                                        END IF;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19; -- Consolidated cur6 to cur
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20; -- Consolidated cur7 to cur
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5; -- Consolidated cur8 to cur
        END;
        END IF;

EXCEPTION -- Exception block moved to the end of the main BEGIN...END block

            WHEN NO_DATA_FOUND THEN
                -- "ErrMsg" := 'No data found'; -- This line is redundant if "ErrMsg" is not used in the cursor output for this block
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Primary_ClientDetail', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_primary_clientdetail_logo(IN p_loginid character varying, IN p_orgid bigint, IN p_primaryclient_uuid character varying, IN p_logopath character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

    DECLARE
        V_OrgID      BIGINT;
        V_OrgCode    VARCHAR(50);
        V_LogoPath   VARCHAR(300);
        v_handler_invoked TEXT;
        "ErrMsg"           TEXT; -- Declared "ErrMsg" as it is used in the EXCEPTION block

    BEGIN

        -- Main logic
        SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
        SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgId = P_OrgId;

        IF (V_OrgID IS NOT NULL) THEN -- Replaced COALESCE(V_OrgID, '') <> '' with V_OrgID IS NOT NULL for BIGINT type
        BEGIN
            IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
            BEGIN
                IF (V_OrgID = P_OrgId) THEN
                BEGIN
                    IF EXISTS(SELECT 'X' FROM PrimaryClientDetail WHERE PrimaryClient_UUID = P_PrimaryClient_UUID AND RowStatus = 'A' LIMIT 1) THEN
                    BEGIN

                        SELECT LogoPath INTO V_LogoPath FROM PrimaryClientDetail WHERE PrimaryClient_UUID = P_PrimaryClient_UUID AND RowStatus = 'A' LIMIT 1;

                        UPDATE PrimaryClientDetail
                        SET LogoPath = P_LogoPath
                        WHERE PrimaryClient_UUID = P_PrimaryClient_UUID;

                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 2; -- Consolidated cur2 to cur

                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 12; -- Consolidated cur3 to cur
                    END;
                    END IF;

                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19; -- Consolidated cur4 to cur
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20; -- Consolidated cur5 to cur
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5; -- Consolidated cur6 (implied) to cur
        END;
        END IF;

    EXCEPTION
        -- EXCEPTION block moved to the end of the main BEGIN...END block as per PL/pgSQL syntax
        WHEN NO_DATA_FOUND THEN
            "ErrMsg" := 'No data found';
            Open cur for
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
            INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
            VALUES ('Insert_Primary_ClientDetail_Logo', "ErrMsg");

            Open cur for
            SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
            FROM StatusMessage as s
            WHERE sm_id = 11;

    END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_processheaddetails(IN p_loginid character varying, IN p_orgid bigint, IN p_processheadname character varying, IN p_subclientid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    V_OrgID BIGINT;
    V_ProcessHead_UUID VARCHAR(50);
    V_OrgCode VARCHAR(50);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declare "ErrMsg" for exception messages
BEGIN

    SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN -- Changed from COALESCE(V_OrgID, '') <> '' to check for NULL
    BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgID) THEN
            BEGIN
                IF EXISTS(SELECT 'X' FROM ClientDetail WHERE Client_UUID = P_SubClientID AND OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                    IF NOT EXISTS(SELECT 'X' FROM ProcessHead WHERE ProcessHeadName = P_ProcessHeadName AND Client_UUID = P_SubClientID AND OrgID = P_OrgID LIMIT 1) THEN
                    BEGIN
                        V_ProcessHead_UUID := UPPER(REPLACE(gen_random_uuid()::TEXT, '-', '')); -- Use gen_random_uuid() and cast to TEXT

                        INSERT INTO ProcessHead(ProcessHead_UUID, ProcessHeadName, Client_UUID, Created, CreatedBy, OrgID)
                        VALUES
                        (V_ProcessHead_UUID, P_ProcessHeadName, P_SubClientID, CURRENT_TIMESTAMP, P_LoginID, P_OrgID);

                        SELECT s.sts, s.msg INTO sts, msg, V_ProcessHead_UUID AS processheadid FROM StatusMessage as s WHERE sm_ID = 94;
                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 80; -- Consolidated to single cursor
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 82; -- Consolidated to single cursor
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 19; -- Consolidated to single cursor
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 20; -- Consolidated to single cursor
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 5; -- Consolidated to single cursor
    END;
    END IF;

EXCEPTION -- Exception block moved to its correct position
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_ProcessHeadDetails', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_replaceassetdetails(IN p_loginid character varying, IN p_orgid bigint, IN p_replacingassetid character varying, IN p_assettype character varying, IN p_leasepartner character varying, IN p_makevalue character varying, IN p_vehiclecity character varying, IN p_boxstatus character varying, IN p_chassisnumber character varying, IN p_leaseagreementnum character varying, IN p_clientid character varying, IN p_vehiclenumber character varying, IN p_leasestartdate character varying, IN p_leaseenddate character varying, IN p_yearofmodel character varying, IN p_iotdevice character varying, IN p_comments character varying, IN p_replacedate character varying, IN p_replacereason character varying, IN p_statuscode character varying, IN p_statussubcode character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE V_OrgID 			BIGINT;
    V_AD_ID				BIGINT;
    V_AssetID 			VARCHAR(50);
    V_EmpID 			VARCHAR(50);
    V_ASL_UUID 			VARCHAR(50);
    V_EmpAsset_UUID		VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
    
	SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgID) THEN	
			BEGIN  		
				IF EXISTS(SELECT 'X' FROM AssetDetails WHERE OrgID = P_OrgID AND AssetID = P_ReplacingAssetID AND ReplaceAssetID IS NULL LIMIT 1) THEN
				BEGIN
					IF EXISTS(SELECT 'X' FROM AssetDetails WHERE ChassisNumber = P_ChassisNumber AND OrgID = P_OrgID LIMIT 1) THEN		
					BEGIN
						SELECT sts, 'This Chasis number already assigned to another Vehicle'  AS msg FROM StatusMessage as s WHERE sm_ID = 95;
					END;
					ELSE IF EXISTS(SELECT 'X' FROM AssetDetails WHERE VehicleNumber = P_VehicleNumber AND OrgID = P_OrgID LIMIT 1) THEN		
					BEGIN
						SELECT sts, 'This Vehicle number already assigned to another Vehicle' AS msg FROM StatusMessage as s WHERE sm_ID = 96;
					END;
					ELSE
					BEGIN
						SELECT EmpID INTO V_EmpID FROM AssetDetails WHERE OrgID = P_OrgID AND AssetID = P_ReplacingAssetID LIMIT 1;
                        
--                        START TRANSACTION;
                        
                        V_AssetID := UPPER(REPLACE(UUID(), '-', ''));
                        
						INSERT INTO AssetDetails(AssetID, AssetType, LeasePartner, MakeValue, 
                        VehicleCity, BoxStatus, ChassisNumber, LeaseAgreementNum, ClientID, 
                        VehicleNumber, LeaseStartDate, LeaseEndDate, YearofModel, IOTDevice, 
                        Comments, StatusCode, StatusSubCode, StatusAssignDate, EmpID, 
                        AssignLocation, AssignDate, AssignTime, AssignComments, UsageType, 
                        RowStatus, Created, OrgID, CreatedBy)			
						SELECT V_AssetID, UPPER(REPLACE(P_AssetType, ' ', '_')), P_LeasePartner, P_MakeValue, 
                        P_VehicleCity, P_BoxStatus, P_ChassisNumber, P_LeaseAgreementNum, P_ClientID, 
                        P_VehicleNumber, P_LeaseStartDate, P_LeaseEndDate, P_YearofModel, P_IOTDevice, 
                        P_Comments, CASE WHEN EmpID IS NOT NULL THEN StatusCode ELSE 'IDLE' END, 
						CASE WHEN EmpID IS NOT NULL THEN StatusSubCode ELSE 'READY_TO_ASSIGN' END, CURRENT_DATE, EmpID, 
                        AssignLocation, CURRENT_DATE, DATE_FORMAT(NOW(), '%H:%i'), AssignComments, UsageType, 
                        'A', NOW(3), P_OrgID, P_LoginID					
                        FROM AssetDetails
                        WHERE AssetID = P_ReplacingAssetID;
						
--						SQL_SAFE_UPDATES := 0;
						UPDATE AssetDetails
						SET 
						EmpID				= NULL,
						AssignLocation 		= NULL,
						AssignDate 			= NULL, 
						AssignTime			= NULL,
						AssignComments		= NULL,
						UsageType			= NULL,
						StatusCode			= 'IDLE',
						StatusSubCode		= 'READY_TO_ASSIGN',
                        StatusAssignDate	= CURRENT_DATE,
						ReplaceAssetID		= V_AssetID,
                        ReplaceDate			= P_ReplaceDate,
                        ReplaceReason		= P_ReplaceReason,
						LastUpdated			= NOW(3),
						OrgID 				= P_OrgID,
						UpdatedBy			= P_LoginID
						WHERE AssetID = P_ReplacingAssetID;
                        
                        IF (COALESCE(V_EmpID, '') <> '') THEN
                        BEGIN
							V_EmpAsset_UUID := UPPER(REPLACE(UUID(), '-', ''));
							
                            UPDATE EmployeeAsset_History
							SET
							UnAssignDate	= CURRENT_DATE,
                            UnAssignTime	= DATE_FORMAT(NOW(), '%H:%i'),
							Updated 		= NOW(3),
							UpdatedBy 		= P_LoginID
							WHERE AssetID = P_ReplacingAssetID AND EmpID = V_EmpID;
							                            
							INSERT INTO EmployeeAsset_History(EmpAsset_UUID, AssetType, AssetID, EmpID, AssignDate, AssignTime, 
							AssignComments, AssignLocation, Created, CreatedBy, OrgID, F_Status)
							SELECT V_EmpAsset_UUID, 'VEHICLE', V_AssetID, EmpID, CURRENT_DATE, DATE_FORMAT(NOW(), '%H:%i'), 
							NULL, AssignLocation, NOW(3), P_LoginId, P_OrgId, 1
							FROM AssetDetails 
							WHERE AssetID = P_ReplacingAssetID;
						END;
                        END IF;
                        
						INSERT INTO AssetReplacement_Logs(ARL_UUID, AssetID, VehicleNumber, ReplaceAssetID, 
                        ReplaceVehicleNumber, ReplaceDate, ReplaceReason, AssetType, RowStatus, Created, OrgID, CreatedBy)
                        SELECT UPPER(REPLACE(UUID(), '-', '')), P_ReplacingAssetID, VehicleNumber, V_AssetID, 
                        P_VehicleNumber, NOW(3), P_ReplaceReason, 'VEHICLE', 'A', NOW(3), P_OrgID, P_LoginID
                        FROM AssetDetails
                        WHERE OrgID = P_OrgID AND AssetID = P_ReplacingAssetID;
						
						INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, 
                        StatusCode, StatusSubCode, StatusAssignDate, OrgID, CreatedBy)
						SELECT UPPER(REPLACE(UUID(), '-', '')), P_ReplacingAssetID, 'VEHICLE', 
                        'IDLE', 'READY_TO_ASSIGN', CURRENT_DATE, P_OrgID, P_LoginID
                        FROM AssetStatus_Logs 
                        WHERE OrgID = P_OrgID AND AssetID = P_ReplacingAssetID AND StatusCode <> 'IDLE'
                        ORDER BY ASL_ID DESC LIMIT 1; 
						
						INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, StatusCode, StatusSubCode, 
                        StatusAssignDate, OrgID, Created, CreatedBy, RowStatus)
						SELECT UPPER(REPLACE(UUID(), '-', '')), V_AssetID, 'VEHICLE', 
                        CASE WHEN EmpID IS NOT NULL THEN StatusCode ELSE 'IDLE' END, 
						CASE WHEN EmpID IS NOT NULL THEN StatusSubCode ELSE 'READY_TO_ASSIGN' END, 
                        CURRENT_DATE, P_OrgID, NOW(3), P_LoginID, 'A'
                        FROM AssetDetails
                        WHERE AssetID = P_ReplacingAssetID;
                        
						SELECT MAX(AD_ID) INTO V_AD_ID FROM AssetDetails LIMIT 1;
						SELECT s.sts, s.msg INTO sts, msg, V_AD_ID AS ast_autoincr, P_ReplacingAssetID AS old_assetid, 
                        V_AssetID AS assetid, V_EmpAsset_UUID AS emp_asset_id FROM StatusMessage as s WHERE sm_id = 149;
--						COMMIT;
					END;
                    END IF;
                    END IF;
				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 36;
				END;
				END IF;
            END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_ReplaceAssetDetails', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
                        
                        
                        
                        
                        
						
						





END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_reports_assetemphistory_generate(IN p_loginid character varying, IN p_orgid bigint, IN p_assetids json, IN p_fromdate character varying, IN p_todate character varying, IN p_userselectedcolumns json, IN p_exportfilename character varying, IN p_exportfiletype json, IN p_generatetimeepoch character varying, IN p_reportstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

DECLARE 
	V_OrgID BIGINT;
    V_AEHReport_UUID    VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN

        

        SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (COALESCE(V_OrgID, '') <> '') THEN
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgId) THEN
                        BEGIN
                                V_AEHReport_UUID := UPPER(REPLACE(UUID(), '-', ''));

                                INSERT INTO AssetEmpHistoryReportGenerate(AEHReport_UUID, AssetID, FromDate, ToDate, AssetType,
				                UserSelectedColumns, ExportFileName, ExportFileType, GenerateTime,
				                GenerateTimeEpoch, ReportStatus, Created, CreatedBy, OrgID)
				                VALUES(V_AEHReport_UUID, P_AssetIDs, P_FromDate, P_ToDate, 'VEHICLE',
				                P_UserSelectedColumns, P_ExportFileName, P_ExportFileType, CURRENT_TIMESTAMP,
				                                P_GenerateTimeEpoch, P_ReportStatus, CURRENT_TIMESTAMP, P_LoginId, P_OrgID);

                                SELECT s.sts, s.msg INTO sts, msg, V_AEHReport_UUID AS aehreport_uuid FROM StatusMessage as s WHERE sm_id = 1;
                        END;

                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

		EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Reports_AssetEmpHistory_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;



END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_reports_doc_generate(IN p_loginid character varying, IN p_orgid bigint, IN p_doctype json, IN p_fromdate character varying, IN p_todate character varying, IN p_userselectedcolumns json, IN p_exportfilename character varying, IN p_exportfiletype json, IN p_generatetimeepoch character varying, IN p_reportstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

    DECLARE 
	V_OrgID			BIGINT;
    V_DRGID_UUID	VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				V_DRGID_UUID := UPPER(REPLACE(UUID(), '-', ''));
                    
				INSERT INTO DocumentReportsGenerate(DRGID_UUID, DocType, FromDate, ToDate, UserSelectedColumns, ExportFileName, ExportFileType, GenerateTime, 
				GenerateTimeEpoch, ReportStatus, Created, CreatedBy, OrgID)
				VALUES(V_DRGID_UUID, P_DocType, P_FromDate, P_ToDate, P_UserSelectedColumns, P_ExportFileName, P_ExportFileType, NOW(3), 
				P_GenerateTimeEpoch, P_ReportStatus, NOW(3), P_LoginId, P_OrgID);

				SELECT s.sts, s.msg INTO sts, msg, V_DRGID_UUID AS drgid_uuid FROM StatusMessage as s WHERE sm_id = 1;
			END;
			
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;
	
	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Reports_Doc_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_reports_doc_scheduledetails(IN p_loginid character varying, IN p_orgid bigint, IN p_rsd_uuid character varying, IN p_doctype json, IN p_schedulename character varying, IN p_emailid json, IN p_fromdate character varying, IN p_todate character varying, IN p_reporttime character varying, IN p_exportfiletype json, IN p_scheduletype character varying, IN p_savemode character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE 
	V_OrgId 				BIGINT;
    V_EmpID					VARCHAR(50);
    V_RSD_UUID				VARCHAR(50);
    V_T_EmailID 			VARCHAR(50);
    V_ScheduleName			VARCHAR(50);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	
	
	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN    
--				DROP TEMPORARY TABLE IF EXISTS TempDocSchedule;
--				CREATE TEMPORARY TABLE TempDocSchedule
--				SELECT T_EmailID FROM LATERAL
--				(
-- SELECT (json_data->>')::VARCHAR(1000) AS T_EmailID
--				FROM (SELECT JSONB_PATH_QUERY(P_EmailID::JSONB, "$[*]") json_data) t)jt;
        
				IF (LOWER(P_Savemode) = 'create') THEN
				BEGIN
					IF NOT EXISTS(SELECT 'X' FROM ReportsScheduleDetails WHERE RSD_UUID = P_RSD_UUID LIMIT 1) THEN
					BEGIN						
						V_RSD_UUID := UPPER(REPLACE(UUID(), '-',''));
						
						INSERT INTO ReportsScheduleDetails(RSD_UUID, DocType, ExpiryDuration, ScheduleName, EmailID, FromDate, ToDate, ReportTime,
						ExportFileType, ScheduleType, RowStatus, Created, CreatedBy, OrgID)
						SELECT V_RSD_UUID, P_DocType, NULL, P_ScheduleName, T_EmailID, P_FromDate, P_ToDate, P_ReportTime, 
						UPPER(P_ExportFileType), UPPER(P_ScheduleType), 'A', NOW(3), P_LoginId, P_OrgId
						FROM TempDocSchedule;

						SELECT s.sts, s.msg INTO sts, msg, V_RSD_UUID AS rsd_id FROM StatusMessage as s WHERE sm_id = 1;
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 39;
					END;
					END IF;
				END;
				ELSE IF (LOWER(P_Savemode) = 'modify') THEN
				BEGIN
					IF EXISTS(SELECT 'X' FROM ReportsScheduleDetails WHERE RSD_UUID = P_RSD_UUID LIMIT 1) THEN
					BEGIN							
                        IF EXISTS(SELECT 'X' FROM ReportsScheduleDetails WHERE RSD_UUID = P_RSD_UUID AND EmailID IN (SELECT EmailID FROM TempDocSchedule) LIMIT 1) THEN
						BEGIN
--							SQL_SAFE_UPDATES := 0;	                       
							UPDATE ReportsScheduleDetails R
							SET
							FromDate			= P_FromDate,
							ToDate			= P_ToDate,
							ReportTime		= P_ReportTime,
							ExportFileType	= UPPER(P_ExportFileType),
							ScheduleType		= UPPER(P_ScheduleType),
							EmailID       	= T.T_EmailID,
							UpdatedBy			= P_LoginId,
							Updated			= NOW(3),
							R.OrgId				= P_OrgId
							FROM TempDocSchedule T WHERE R.EmailID = T.T_EmailID
							AND R.RSD_UUID = P_RSD_UUID;          
						END;
						END IF;
                        
						IF EXISTS(SELECT 'X' FROM ReportsScheduleDetails WHERE RSD_UUID <> P_RSD_UUID AND EmailID IN (SELECT EmailID FROM TempDocSchedule) LIMIT 1) THEN
						BEGIN
							SELECT ScheduleName INTO V_ScheduleName FROM ReportsScheduleDetails WHERE RSD_UUID = P_RSD_UUID LIMIT 1;
                            
--							SQL_SAFE_UPDATES := 0;	
							DELETE FROM ReportsScheduleDetails 
							WHERE RSD_UUID = P_RSD_UUID AND EmailID NOT IN (SELECT T_EmailID FROM TempDocSchedule);
							

							INSERT INTO ReportsScheduleDetails(RSD_UUID, DocType, ExpiryDuration, ScheduleName, EmailID, FromDate, ToDate, 
                            ReportTime, ExportFileType, ScheduleType, RowStatus, Created, CreatedBy, Updated, UpdatedBy, OrgID)
							SELECT P_RSD_UUID, P_DocType, NULL, V_ScheduleName, T_EmailID, P_FromDate, P_ToDate, 
                            P_ReportTime, UPPER(P_ExportFileType), UPPER(P_ScheduleType), 'A', NULL, P_LoginId, NOW(3), P_LoginId, P_OrgId
							FROM TempDocSchedule 
                            WHERE T_EmailID NOT IN (SELECT EmailID FROM ReportsScheduleDetails WHERE RSD_UUID = P_RSD_UUID);
						END;
                        END IF;
                        
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;                      
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 39;
					END;
					END IF;
				END;
			ELSE
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 25;
			END;
			END IF;
			END IF;
		
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Reports_Doc_ScheduleDetails', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;


END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_reports_employee_sim_generate(IN p_loginid character varying, IN p_orgid bigint, IN p_empid json, IN p_userselectedcolumns json, IN p_exportfilename character varying, IN p_exportfiletype json, IN p_generatetimeepoch character varying, IN p_reportstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor, INOUT cur3 refcursor DEFAULT 'cur3'::refcursor, INOUT cur4 refcursor DEFAULT 'cur4'::refcursor, INOUT cur5 refcursor DEFAULT 'cur5'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

DECLARE 
	V_OrgId         BIGINT;
    V_ReportID  VARCHAR(50);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declared "ErrMsg"
BEGIN

        SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (COALESCE(V_OrgID, '') <> '') THEN
        BEGIN
                IF EXISTS(SELECT 1 FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgId) THEN
                        BEGIN
                                V_ReportID := UPPER(REPLACE(gen_random_uuid()::text, '-', '')); -- Fixed: UUID() to gen_random_uuid()::text

                                INSERT INTO EmployeeSimReportGenerate(ESR_UUID, UserSelectedColumns, ExportFileName,
				                ExportFileType, GenerateTime, GenerateTimeEpoch, ReportStatus, Created, CreatedBy, OrgID)
				                VALUES(V_ReportID, P_UserSelectedColumns, P_ExportFileName, P_ExportFileType, CURRENT_TIMESTAMP,
				                P_GenerateTimeEpoch, P_ReportStatus, CURRENT_TIMESTAMP, P_LoginId, P_OrgID);

                                DROP TABLE IF EXISTS TempEmpAssetSchedule;

                                -- Fixed: CREATE TEMPORARY TABLE syntax and JSON parsing
				                CREATE TEMP TABLE TempEmpAssetSchedule (
				                    ESRM_UUID VARCHAR(50),
				                    EmpID VARCHAR(1000)
				                );

				                INSERT INTO TempEmpAssetSchedule (ESRM_UUID, EmpID)
				                SELECT
				                    UPPER(REPLACE(gen_random_uuid()::text, '-','')) AS ESRM_UUID,
				                    emp_id::VARCHAR(1000) AS EmpID
				                FROM jsonb_array_elements_text(P_EmpID::JSONB) AS emp_id;

                                INSERT INTO EmployeeSimReportGenMapping(ESRM_UUID, ESR_UUID, EmpID, Created, CreatedBy, OrgID)
                				SELECT ESRM_UUID, V_ReportID, EmpID, CURRENT_TIMESTAMP,  P_LoginId, P_OrgID FROM TempEmpAssetSchedule;
--                                COMMIT;

                                SELECT s.sts, s.msg INTO sts, msg, V_ReportID AS reportid FROM StatusMessage as s WHERE sm_id = 1;
                        END;

                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

EXCEPTION -- EXCEPTION block moved to the end of the main BEGIN...END block
            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Reports_Employee_Sim_Generate', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_reports_employee_sim_schedule(IN p_loginid character varying, IN p_orgid bigint, IN p_ess_uuid character varying, IN p_empid json, IN p_schedulename character varying, IN p_emailid json, IN p_fromdate character varying, IN p_todate character varying, IN p_reporttime character varying, IN p_exportfiletype json, IN p_scheduletype character varying, IN p_savemode character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

        DECLARE 
		V_OrgId         BIGINT;
    	V_ESS_UUID  VARCHAR(50);
    	V_ESSM_UUID VARCHAR(50);
		v_handler_invoked TEXT;
		"ErrMsg" TEXT; -- Declare "ErrMsg" variable

BEGIN

        SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (COALESCE(V_OrgID, '') <> '') THEN
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgId) THEN
                        BEGIN
                                DROP  TABLE IF EXISTS TempEmpIDDetails;
                                CREATE TEMP TABLE TempEmpIDDetails AS -- Fixed: AS SELECT
                                SELECT (json_data #>> '{}')::VARCHAR(1000) AS EmpID -- Fixed JSON path query and cast
                                FROM (SELECT JSONB_PATH_QUERY(P_EmpID::JSONB, '$[*]') json_data) t;

                                DROP  TABLE IF EXISTS TempEmpMailDetails;
                                CREATE TEMP TABLE TempEmpMailDetails AS -- Fixed: AS SELECT
                                SELECT (json_data #>> '{}')::VARCHAR(1000) AS T_EmailID -- Fixed JSON path query and cast
                                FROM (SELECT JSONB_PATH_QUERY(P_EmailID::JSONB, '$[*]') json_data) t;

                                IF (LOWER(P_Savemode) = 'create') THEN
                                BEGIN
                                        IF NOT EXISTS(SELECT 'X' FROM EmployeeSimScheduleDetails WHERE ESS_UUID = P_ESS_UUID AND OrgId = P_OrgId LIMIT 1) THEN
                                        BEGIN
                                                V_ESS_UUID := UPPER(REPLACE(gen_random_uuid()::TEXT, '-','')); -- Fixed: UUID() -> gen_random_uuid()
                                                V_ESSM_UUID := UPPER(REPLACE(gen_random_uuid()::TEXT, '-','')); -- Fixed: UUID() -> gen_random_uuid()

                                                INSERT INTO EmployeeSimScheduleDetails(ESS_UUID, ScheduleName, EmailID, FromDate, ToDate,
                                                ReportTime, ExportFileType, ScheduleType, RowStatus, Created, CreatedBy, OrgID)
                                                SELECT V_ESS_UUID, P_ScheduleName, T_EmailID, P_FromDate, P_ToDate,
                        						P_ReportTime, UPPER(P_ExportFileType #>> '{}'), UPPER(P_ScheduleType), 'A', CURRENT_TIMESTAMP, P_LoginId, P_OrgId -- Fixed P_ExportFileType JSON handling
                                                FROM TempEmpMailDetails;

                                                INSERT INTO EmployeeSimScheduleMapping(ESSM_UUID, ESS_UUID, EmpID, Created, CreatedBy, OrgID)
                                                SELECT V_ESSM_UUID, V_ESS_UUID, EmpID, CURRENT_TIMESTAMP, P_LoginId, P_OrgId
                                                FROM TempEmpIDDetails;


                                                SELECT s.sts, s.msg INTO sts, msg, V_ESS_UUID AS ess_id FROM StatusMessage as s WHERE sm_id = 1;
                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 25;
                                        END;
                                        END IF;
                                END;
                                ELSE IF (LOWER(P_Savemode) = 'modify') THEN
                                BEGIN
                                        IF EXISTS(SELECT 'X' FROM EmployeeSimScheduleDetails WHERE ESS_UUID = P_ESS_UUID AND OrgId = P_OrgId LIMIT 1) THEN
                                        BEGIN
                                                IF EXISTS(SELECT 'X' FROM EmployeeSimScheduleDetails WHERE ESS_UUID = P_ESS_UUID AND EmailID IN (SELECT T_EmailID FROM TempEmpMailDetails) LIMIT 1) THEN
                                                BEGIN

                                                        UPDATE EmployeeSimScheduleDetails ES
                                                        SET
                            							ScheduleName                = P_ScheduleName,
                                                        FromDate                        = P_FromDate,
                                                        ToDate                  = P_ToDate,
                                                        ReportTime              = P_ReportTime,
                                                        ExportFileType  = UPPER(P_ExportFileType #>> '{}'), -- Fixed P_ExportFileType JSON handling
                                                        ScheduleType            = UPPER(P_ScheduleType),
                                                        EmailID         = T.T_EmailID,
                                                        UpdatedBy               = P_LoginId,
                                                        Updated                 = NOW(), -- Fixed: Removed (3)
                                                        OrgId                   = P_OrgId -- Fixed: Removed ES. prefix for OrgId in SET clause
                                                        FROM TempEmpMailDetails T WHERE ES.EmailID = T.T_EmailID AND ES.ESS_UUID = P_ESS_UUID; -- Added ES.ESS_UUID to WHERE clause
                                                END;
                        						END IF;

                                                IF EXISTS(SELECT 'X' FROM EmployeeSimScheduleDetails WHERE ESS_UUID <> P_ESS_UUID AND EmailID IN (SELECT T_EmailID FROM TempEmpMailDetails) LIMIT 1) THEN
                                                BEGIN
                                                        SELECT ESSM_UUID INTO V_ESSM_UUID FROM EmployeeSimScheduleMapping WHERE ESS_UUID = P_ESS_UUID LIMIT 1;

                                                        DELETE FROM EmployeeSimScheduleDetails
                                                        WHERE ESS_UUID = P_ESS_UUID AND EmailID NOT IN (SELECT T_EmailID FROM TempEmpMailDetails);

                                                        DELETE FROM EmployeeSimScheduleMapping
                                                        WHERE ESS_UUID = P_ESS_UUID AND EmpID NOT IN (SELECT EmpID FROM TempEmpIDDetails);

                                                        INSERT INTO EmployeeSimScheduleDetails(ESS_UUID, ScheduleName, EmailID, FromDate, ToDate,
                                                        ReportTime, ExportFileType, ScheduleType, RowStatus, Updated, UpdatedBy, OrgID)
                                                        SELECT P_ESS_UUID, P_ScheduleName, T_EmailID, P_FromDate, P_ToDate, P_ReportTime,
                                                        UPPER(P_ExportFileType #>> '{}'), UPPER(P_ScheduleType), 'A', CURRENT_TIMESTAMP, P_LoginId, P_OrgId -- Fixed P_ExportFileType JSON handling
                                                        FROM TempEmpMailDetails
                                                        WHERE T_EmailID NOT IN (SELECT EmailID FROM EmployeeSimScheduleDetails WHERE ESS_UUID = P_ESS_UUID);

                                                        INSERT INTO EmployeeSimScheduleMapping(ESSM_UUID, ESS_UUID, EmpID, Created, CreatedBy, OrgID)
                                                        SELECT V_ESSM_UUID, P_ESS_UUID, EmpID, CURRENT_TIMESTAMP, P_LoginId, P_OrgId
                                                        FROM TempEmpIDDetails
							                            WHERE EmpID NOT IN (SELECT EmpID FROM EmployeeSimScheduleMapping WHERE ESS_UUID = P_ESS_UUID); -- Added WHERE clause to prevent duplicate inserts
							                                                END;
                        						END IF;


                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;
                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 39;
                                        END;
                                        END IF;
                                END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 25;
                        END;
                        END IF;
                        END IF;

                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

        EXCEPTION -- EXCEPTION block moved to the end of the main BEGIN block
            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Reports_Employee_Sim_Schedule', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_reports_employeeassets_generate(IN p_loginid character varying, IN p_orgid bigint, IN p_empid json, IN p_userselectedcolumns json, IN p_exportfilename character varying, IN p_exportfiletype json, IN p_generatetimeepoch character varying, IN p_reportstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    V_OrgId                 BIGINT;
    V_ReportID              VARCHAR(50);
    v_handler_invoked       TEXT;
    "ErrMsg"                      TEXT; -- Declared "ErrMsg" for use in exception handler
BEGIN
    -- The EXCEPTION block needs to be at the end of the BEGIN block it handles.
    -- Moved the main logic into the protected block.

    SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

    IF (COALESCE(V_OrgID, '') <> '') THEN
        BEGIN
            IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                    IF (V_OrgID = P_OrgId) THEN
                        BEGIN
                            V_ReportID := UPPER(REPLACE(UUID(), '-', ''));

                            INSERT INTO EmployeeAssetReport(ReportID, UserSelectedColumns, ExportFileName, ExportFileType, GenerateTime,
                            GenerateTimeEpoch, ReportStatus, Created, CreatedBy, OrgID)
                            VALUES(V_ReportID, P_UserSelectedColumns, P_ExportFileName, P_ExportFileType, CURRENT_TIMESTAMP,
                            P_GenerateTimeEpoch, P_ReportStatus, CURRENT_TIMESTAMP, P_LoginId, P_OrgID);

                            DROP  TABLE IF EXISTS TempEmpAssetSchedule;
                            -- Fix: Corrected syntax for CREATE TEMPORARY TABLE AS SELECT
                            -- Fix: Corrected JSON extraction for EmpID, assuming P_EmpID is an array of objects like [{"EmpID": "value"}]
                            CREATE TEMP TABLE TempEmpAssetSchedule AS
                            SELECT UPPER(REPLACE(UUID(), '-','')) AS EMR_UUID,
                                   (json_data->>'EmpID')::VARCHAR(1000) AS EmpID
                            FROM (SELECT JSONB_PATH_QUERY(P_EmpID::JSONB, "$[*]") json_data) t;

                            INSERT INTO EmployeeReportMapping(EMR_UUID, ReportID, EmpID, Created, CreatedBy, OrgID)
                            SELECT EMR_UUID, V_ReportID, EmpID, CURRENT_TIMESTAMP,  P_LoginId, P_OrgID FROM TempEmpAssetSchedule;
                            COMMIT;

                            -- Consolidated cursor use to 'cur'
                            SELECT s.sts, s.msg INTO sts, msg, V_ReportID AS reportid FROM StatusMessage as s WHERE sm_id = 1;
                        END;
                    ELSE
                        BEGIN
                            -- Consolidated cursor use to 'cur'
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                    END IF;
                END;
            ELSE
                BEGIN
                    -- Consolidated cursor use to 'cur'
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
            END IF;
        END;
    ELSE
        BEGIN
            -- Consolidated cursor use to 'cur'
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
    END IF;

EXCEPTION -- EXCEPTION block moved to correctly wrap the main logic
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Reports_EmployeeAssets_Generate', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_reports_employeeassets_schedule(IN p_loginid character varying, IN p_orgid bigint, IN p_eas_uuid character varying, IN p_empid json, IN p_schedulename character varying, IN p_emailid json, IN p_fromdate character varying, IN p_todate character varying, IN p_reporttime character varying, IN p_exportfiletype json, IN p_scheduletype character varying, IN p_savemode character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

        DECLARE
        V_OrgId         BIGINT;
        V_EAS_UUID      VARCHAR(50);
        V_EAM_UUID      VARCHAR(50);
        v_handler_invoked TEXT;
        "ErrMsg" TEXT; -- Declared "ErrMsg" for exception handling
BEGIN

        SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Changed COALESCE(V_OrgID, '') <> '' to V_OrgID IS NOT NULL for BIGINT
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgId) THEN
                        BEGIN
                                DROP  TABLE IF EXISTS TempEmpIDDetails;
                                CREATE TEMP TABLE TempEmpIDDetails AS -- Fixed syntax: CREATE TEMPORARY TABLE ... AS SELECT ...
                                SELECT (json_data::TEXT)::VARCHAR(1000) AS EmpID -- Fixed JSON extraction (assuming elements are simple text values)
                                FROM (SELECT JSONB_PATH_QUERY(P_EmpID::JSONB, '$[*]') as json_data) t;
--                				ON COMMIT DROP; -- Added ON COMMIT DROP for temporary table cleanup

                                DROP  TABLE IF EXISTS TempEmpMailDetails;
                                CREATE TEMP TABLE TempEmpMailDetails AS -- Fixed syntax: CREATE TEMPORARY TABLE ... AS SELECT ...
                                SELECT (json_data::TEXT)::VARCHAR(1000) AS T_EmailID -- Fixed JSON extraction (assuming elements are simple text values)
                                FROM (SELECT JSONB_PATH_QUERY(P_EmailID::JSONB, '$[*]') as json_data) t;
--                				ON COMMIT DROP; -- Added ON COMMIT DROP for temporary table cleanup

                                IF (LOWER(P_Savemode) = 'create') THEN
                                BEGIN
                                        IF NOT EXISTS(SELECT 'X' FROM EmployeeAssetsScheduleDetails WHERE EAS_UUID = P_EAS_UUID AND OrgId = P_OrgId LIMIT 1) THEN
                                        BEGIN
                                                V_EAS_UUID := UPPER(REPLACE(gen_random_uuid()::TEXT, '-','')); -- Fixed UUID() to gen_random_uuid()
                                                V_EAM_UUID := UPPER(REPLACE(gen_random_uuid()::TEXT, '-','')); -- Fixed UUID() to gen_random_uuid()

                                                INSERT INTO EmployeeAssetsScheduleDetails(EAS_UUID, ScheduleName, EmailID, FromDate, ToDate,
                                                ReportTime, ExportFileType, ScheduleType, RowStatus, Created, CreatedBy, OrgID)
                                                SELECT V_EAS_UUID, P_ScheduleName, T_EmailID, P_FromDate, P_ToDate,
                        P_ReportTime, UPPER((P_ExportFileType->>0)::TEXT), UPPER(P_ScheduleType), 'A', CURRENT_TIMESTAMP, P_LoginId, P_OrgId -- Fixed JSON ExportFileType extraction (assuming it's a JSON array with a single string element)
                                                FROM TempEmpMailDetails;

                                                INSERT INTO EmployeeAssetScheduleMapping(EAM_UUID, EAS_UUID, EmpID, Created, CreatedBy, OrgID)
                                                SELECT V_EAM_UUID, V_EAS_UUID, EmpID, CURRENT_TIMESTAMP, P_LoginId, P_OrgId
                                                FROM TempEmpIDDetails;

                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 1;
                        						OPEN cur2 FOR SELECT V_EAS_UUID AS eas_id;
                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 25;
                                        END;
                                        END IF;
                                END;
                                ELSE IF (LOWER(P_Savemode) = 'modify') THEN
                                BEGIN
                                        IF EXISTS(SELECT 'X' FROM EmployeeAssetsScheduleDetails WHERE EAS_UUID = P_EAS_UUID AND OrgId = P_OrgId LIMIT 1) THEN
                                        BEGIN
                                                IF EXISTS(SELECT 'X' FROM EmployeeAssetsScheduleDetails WHERE EAS_UUID = P_EAS_UUID AND EmailID IN (SELECT T_EmailID FROM TempEmpMailDetails) LIMIT 1) THEN -- Changed to T_EmailID
                                                BEGIN

                                                        UPDATE EmployeeAssetsScheduleDetails ER
                                                        SET
                                ScheduleName            = P_ScheduleName,
                                                            FromDate                    = P_FromDate,
                                                            ToDate                          = P_ToDate,
                                                            ReportTime              = P_ReportTime,
                                                            ExportFileType          = UPPER((P_ExportFileType->>0)::TEXT), -- Fixed JSON ExportFileType extraction
                                                            ScheduleType                = UPPER(P_ScheduleType),
                                                            EmailID                 = T.T_EmailID,
                                                            UpdatedBy               = P_LoginId,
                                                            Updated                         = NOW(), -- Fixed NOW(3) to NOW() and corrected parenthesis placement
                                                            OrgId                           = P_OrgId
                                                        FROM TempEmpMailDetails T
                            							WHERE ER.EAS_UUID = P_EAS_UUID AND ER.EmailID = T.T_EmailID; -- Corrected UPDATE ... FROM ... WHERE syntax
                                                END;
                        						END IF;

                                                IF EXISTS(SELECT 'X' FROM EmployeeAssetsScheduleDetails WHERE EAS_UUID <> P_EAS_UUID AND EmailID IN (SELECT T_EmailID FROM TempEmpMailDetails) LIMIT 1) THEN -- Changed to T_EmailID
                                                BEGIN
                                                        SELECT EAM_UUID INTO V_EAM_UUID FROM EmployeeAssetScheduleMapping WHERE EAS_UUID = P_EAS_UUID LIMIT 1;

                                                        DELETE FROM EmployeeAssetsScheduleDetails
                                                        WHERE EAS_UUID = P_EAS_UUID AND EmailID NOT IN (SELECT T_EmailID FROM TempEmpMailDetails); -- Changed to T_EmailID

                                                        DELETE FROM EmployeeAssetScheduleMapping
                                                        WHERE EAS_UUID = P_EAS_UUID AND EmpID NOT IN (SELECT EmpID FROM TempEmpIDDetails);

                                                        INSERT INTO EmployeeAssetsScheduleDetails(EAS_UUID, ScheduleName, EmailID, FromDate, ToDate,
                                                        ReportTime, ExportFileType, ScheduleType, RowStatus, Updated, UpdatedBy, OrgID)
                                                        SELECT P_EAS_UUID, P_ScheduleName, T_EmailID, P_FromDate, P_ToDate, P_ReportTime,
                                                        UPPER((P_ExportFileType->>0)::TEXT), UPPER(P_ScheduleType), 'A', CURRENT_TIMESTAMP, P_LoginId, P_OrgId -- Fixed JSON ExportFileType extraction
                                                        FROM TempEmpMailDetails
                                                        WHERE T_EmailID NOT IN (SELECT EmailID FROM EmployeeAssetsScheduleDetails WHERE EAS_UUID = P_EAS_UUID);


                                                        INSERT INTO EmployeeAssetScheduleMapping(EAM_UUID, EAS_UUID, EmpID, Created, CreatedBy, OrgID)
                                                        SELECT V_EAM_UUID, P_EAS_UUID, EmpID, CURRENT_TIMESTAMP, P_LoginId, P_OrgId
                                                        FROM TempEmpIDDetails;
                                                END;
                        						END IF;


                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 2;
                                                SELECT P_EAS_UUID AS eas_id;
                                        END;
                                        ELSE
                                        BEGIN
                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 39;
                                        END;
                                        END IF;
                                END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 25;
                        END;
                        END IF;
                        END IF;

                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

EXCEPTION -- Exception block moved to the end of the main BEGIN block
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur for
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;
    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Reports_EmployeeAssets_Schedule', "ErrMsg");
        OPEN cur for
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_reports_simemphistory_generate(IN p_loginid character varying, IN p_orgid bigint, IN p_simids json, IN p_fromdate character varying, IN p_todate character varying, IN p_userselectedcolumns json, IN p_exportfilename character varying, IN p_exportfiletype json, IN p_generatetimeepoch character varying, IN p_reportstatus integer, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    V_OrgID             BIGINT;
    V_AEHReport_UUID    VARCHAR(50);
    v_handler_invoked   TEXT;
    "ErrMsg"                  TEXT; -- Declare "ErrMsg" as it is used in the exception block.
BEGIN
    SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN -- Changed COALESCE(V_OrgID, '') <> '' to V_OrgID IS NOT NULL for BIGINT compatibility.
    BEGIN
        IF EXISTS(SELECT 1 FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgId) THEN
            BEGIN
                V_AEHReport_UUID := UPPER(REPLACE(UUID(), '-', ''));

                INSERT INTO AssetEmpHistoryReportGenerate(AEHReport_UUID, AssetID, FromDate, ToDate, AssetType,
                UserSelectedColumns, ExportFileName, ExportFileType, GenerateTime,
                GenerateTimeEpoch, ReportStatus, Created, CreatedBy, OrgID)
                VALUES(V_AEHReport_UUID, P_SimIDs, P_FromDate, P_ToDate, 'SIM',
                P_UserSelectedColumns, P_ExportFileName, P_ExportFileType, CURRENT_TIMESTAMP,
                P_GenerateTimeEpoch, P_ReportStatus, CURRENT_TIMESTAMP, P_LoginId, P_OrgID);

                SELECT s.sts, s.msg INTO sts, msg, V_AEHReport_UUID AS aehreport_uuid FROM StatusMessage as s WHERE sm_id = 1;
            END;

            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
    END;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Reports_SimEmpHistory_Generate', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_rolefeaturemap(IN p_orgid bigint, IN p_createdby character varying, IN p_defaultfeatureid character varying, IN p_roleid character varying, IN p_permissions json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declare "ErrMsg" as it is used in the EXCEPTION block
BEGIN
    BEGIN -- Main logic block to enclose within an exception handler
        IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_CreatedBy LIMIT 1) THEN
        BEGIN
            IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
            BEGIN
                IF EXISTS(SELECT 'X' FROM Roles WHERE RoleID = P_RoleID LIMIT 1) THEN
                BEGIN
                    IF EXISTS(SELECT 'X' FROM RoleFeatureMap WHERE RoleID = P_RoleID LIMIT 1) THEN
                    BEGIN
                        DELETE FROM RoleFeatureMap WHERE RoleID = P_RoleID AND OrgID = P_OrgID;
                    END;
                    END IF;

                    UPDATE Roles
                    SET DefaultFeatureID = P_DefaultFeatureID
                    WHERE RoleID = P_RoleID;

                    INSERT INTO RoleFeatureMap(ModuleID, FeatureID, IsSelect, IsView, IsCreate, IsUpdate, IsDelete, RoleID, OrgID, CreatedBy)
--                    SELECT M.ModuleID, F.FeatureID, F.IsSelect, F.IsView, F.IsCreate, F.IsUpdate, F.IsDelete, P_RoleID, P_OrgID,  P_CreatedBy
--                    FROM LATERAL(
--                     SELECT
--                     (json_data->>'module_id')::VARCHAR(100) AS ModuleID,
--                     (json_data->>'module_name')::VARCHAR(100) AS ModuleName,
--                     (json_data->>'feature')::JSON AS Feature
--                    FROM (SELECT JSONB_PATH_QUERY(P_Permissions::JSONB, '$[*]') json_data) t) M
--                    JOIN LATERAL(
--                     SELECT
--                     (json_data->>'id')::VARCHAR(100) AS FeatureID,
--                     (json_data->>'name')::VARCHAR(100) AS FeatureName,
--                        (json_data->>'select')::BOOLEAN AS IsSelect,
--                       (json_data->>'view')::BOOLEAN AS IsView,
--                     (json_data->>'add')::BOOLEAN AS IsCreate,
--                     (json_data->>'modify')::BOOLEAN AS IsUpdate,
--                     (json_data->>'remove')::BOOLEAN AS IsDelete
--                    FROM (SELECT JSONB_PATH_QUERY(M.feature::JSONB, '$[*]') json_data) t) F;
					 SELECT 
					    (m->>'module_id')::VARCHAR(100) AS ModuleID,
					    (f->>'id')::VARCHAR(100) AS FeatureID,
					    (f->>'select')::BOOLEAN AS IsSelect,
					    (f->>'view')::BOOLEAN AS IsView,
					    (f->>'add')::BOOLEAN AS IsCreate,
					    (f->>'modify')::BOOLEAN AS IsUpdate,
					    (f->>'remove')::BOOLEAN AS IsDelete,
					    P_RoleID,
					    P_OrgID,
					    P_CreatedBy
					FROM jsonb_array_elements(P_Permissions::jsonb) AS m
					CROSS JOIN LATERAL jsonb_array_elements(m->'feature') AS f;

                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 1;

                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 5;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 20;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 5;
        END;
        END IF;
    END; -- End of main logic block
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            "ErrMsg" := 'No data found';
            OPEN cur FOR
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

        WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
            INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
            VALUES ('Insert_RoleFeatureMap', "ErrMsg");

            OPEN cur FOR
            SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
            FROM StatusMessage as s
            WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_roles(IN p_roleid character varying, IN p_rolename character varying, IN p_orgid bigint, IN p_loginuserid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
    DECLARE
        V_OrgID BIGINT;
        V_UserType INT;
        "ErrMsg" TEXT; -- Declared "ErrMsg" for use in EXCEPTION block
BEGIN
    SELECT UserType, OrgId INTO V_UserType, V_OrgID FROM UserDetail WHERE UserID = P_LoginUserID LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN -- Fixed COALESCE(V_OrgID, '') <> '' as V_OrgID is BIGINT
    BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgID LIMIT 1) THEN
        BEGIN
            IF(V_OrgID = P_OrgID) THEN
            BEGIN
                IF NOT EXISTS(SELECT 'X' FROM Roles WHERE RoleID = P_RoleID LIMIT 1) THEN
                BEGIN
                    IF NOT EXISTS(SELECT 'X' FROM Roles WHERE RoleName = P_RoleName AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1)THEN
                    BEGIN
                        INSERT INTO Roles(RoleID, RoleName, OrgID, CreatedBy, UserType)
                        VALUES(P_RoleID, P_RoleName, P_OrgID, P_LoginUserID, V_UserType);

                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 7; -- Consolidated to single cursor
                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 8; -- Consolidated to single cursor
                    END;
                    END IF;
                END;
                ELSIF EXISTS(SELECT 'X' FROM Roles WHERE RoleID = P_RoleID LIMIT 1) THEN -- Fixed ELSE IF to ELSIF
                BEGIN
                    IF NOT EXISTS(SELECT 'X' FROM Roles WHERE Rolename = P_RoleName AND OrgID = P_OrgID AND RoleID <> P_RoleID LIMIT 1) THEN
                    BEGIN
                        UPDATE Roles
                        SET RoleName = P_RoleName,
                            UpdatedBy = P_LoginUserID,
                            Updated = CURRENT_TIMESTAMP
                        WHERE RoleID = P_RoleID;

                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 9; -- Consolidated to single cursor
                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 8; -- Consolidated to single cursor
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 15; -- Consolidated to single cursor
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19; -- Consolidated to single cursor
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20; -- Consolidated to single cursor
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5; -- Consolidated to single cursor
    END;
    END IF;

EXCEPTION -- Moved EXCEPTION block to the end of the BEGIN...END block
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_Roles', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_roles_core(IN p_roleid character varying, IN p_rolename character varying, IN p_roledescription character varying, IN p_roletype integer, IN p_orgid bigint, IN p_loginuserid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
     
    DECLARE 
	V_OrgID    BIGINT;
    V_UserType INT;
BEGIN

    
    SELECT UserType, OrgId INTO V_UserType, V_OrgID FROM UserDetail WHERE UserID = P_LoginUserID LIMIT 1;

    IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
            
            IF (V_UserType = 1 OR V_OrgID = P_OrgID) THEN
            BEGIN  
                
				IF NOT EXISTS(SELECT 'X' FROM Roles WHERE RoleID = P_RoleID LIMIT 1) THEN
				BEGIN
					IF NOT EXISTS(SELECT 'X' FROM Roles WHERE RoleName = P_RoleName AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
					BEGIN
						INSERT INTO Roles(RoleID, RoleName, RoleDescription, RoleType, OrgID, CreatedBy, UserType) 
						VALUES(P_RoleID, P_RoleName, P_RoleDescription, P_RoleType, P_OrgID, P_LoginUserID, V_UserType);    
						
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 7; 
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 8; 
					END;
					END IF;
				END;
				ELSE IF EXISTS(SELECT 'X' FROM Roles WHERE RoleID = P_RoleID LIMIT 1) THEN
				BEGIN
					IF NOT EXISTS(SELECT 'X' FROM Roles WHERE RoleName = P_RoleName AND OrgID = P_OrgID AND RoleID <> P_RoleID LIMIT 1) THEN
					BEGIN
						UPDATE Roles 
						SET 
						RoleName        	= P_RoleName,     
						RoleDescription 	= P_RoleDescription,
						UpdatedBy       	= P_LoginUserID,
						Updated         	= NOW(3)
						WHERE RoleID  = P_RoleID;
						
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 9; 
					END;
					ELSE
					BEGIN
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 8; 
					END;
					END IF;
				END;
				ELSE
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 15; 
				END;
				END IF;
                END IF;
			END;
            ELSE 
			BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19; 
			END;
            END IF;
		END;
        ELSE 
		BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20; 
		END;
        END IF;
	END;
    ELSE 
	BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5; 
	END;
    END IF;
	
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_simdetails(IN p_loginid character varying, IN p_orgid bigint, IN p_simid character varying, IN p_emirates character varying, IN p_simactivedate character varying, IN p_simimeino character varying, IN p_simpartner character varying, IN p_simmobilenum character varying, IN p_clientid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

	DECLARE V_OrgID 	BIGINT;
 V_SimID 	VARCHAR(50);
 V_SD_ID	BIGINT;
 V_Flag	SMALLINT;
BEGIN
      
  	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
      
  	IF (COALESCE(V_OrgID, '') <> '') THEN
  	BEGIN
  		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
  		BEGIN
  			IF (V_OrgID = P_OrgId) THEN
  			BEGIN
  				IF(COALESCE(P_SimID, '') = '') THEN
  				BEGIN
  					IF NOT EXISTS (SELECT 'X' FROM SimDetails WHERE SimIMEINo = P_SimIMEINo LIMIT 1) THEN
  					BEGIN
  						IF NOT EXISTS (SELECT 'X' FROM SimDetails WHERE SimMobileNum = P_SimMobileNum LIMIT 1) THEN
  						BEGIN
							V_SimID := UPPER(REPLACE(UUID(), '-', ''));
                              
  							INSERT INTO SimDetails(SimID, Emirates, SimActiveDate, SimIMEINo, SimPartner, SimMobileNum, ClientID, RowStatus, Created, OrgID, CreatedBy) 
  							VALUES
  							(V_SimID, P_Emirates, P_SimActiveDate, P_SimIMEINo, P_SimPartner, P_SimMobileNum, P_ClientID, 'A', NOW(3), P_OrgID, P_LoginId);
  							
                            SELECT MAX(SD_ID) INTO V_SD_ID FROM SimDetails LIMIT 1;
							SELECT s.sts, s.msg INTO sts, msg, V_SD_ID AS sim_autoincr, V_SimID AS simid FROM StatusMessage as s WHERE SM_ID = 115;
  						END;
  						ELSE
  						BEGIN
  							SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 56;
  						END;
  						END IF;
  					END;
  					ELSE
  					BEGIN
  						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 55;
  					END;
  					END IF; 
  				END;
  				ELSE IF EXISTS (SELECT 'X' FROM SimDetails WHERE SimID = P_SimID AND OrgId = P_OrgId LIMIT 1) THEN
  				BEGIN
  					SELECT JSON_ARRAYAGG(JSON_OBJECT("SimID", SimID, "Emirates",  Emirates, "SimActiveDate",  SimActiveDate, 
					"SimIMEINo", SimIMEINo, "SimPartner", SimPartner, "SimMobileNum", SimMobileNum, "ClientID", ClientID)) AS simdetails
                    FROM SimDetails
                    WHERE SimID = P_SimID AND OrgId = P_OrgId;
  
--  					SQL_SAFE_UPDATES := 0;
  					UPDATE SimDetails
  					SET 
					Emirates            	= P_Emirates, 
  					SimActiveDate           = P_SimActiveDate, 
  					SimPartner             	= P_SimPartner, 
                    ClientID				= P_ClientID,
  					LastUpdated           	= NOW(3),
  					UpdatedBy              	= P_LoginId
  					WHERE SimID = P_SimID;
  					
                    SELECT SD_ID, SimID INTO V_SD_ID, V_SimID FROM SimDetails WHERE SimID = P_SimID AND OrgId = P_OrgId;
                    
  					SELECT sts, CONCAT('SIM details ', LOWER(msg)) AS msg, V_SD_ID AS sim_autoincr, P_SimID AS simid 
                    FROM StatusMessage as s WHERE sm_id = 2;			
                    
  				END; 
  				ELSE
  				BEGIN
  					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 36;
  				END;
  				END IF;
  				END IF;
  			END;
              
  	
  			ELSE 
  			BEGIN
  				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
  			END;
  			END IF;
  		END;
  		ELSE 
  		BEGIN 
  			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
  		END;
  		END IF;
  	END;
  	ELSE 
  	BEGIN 
  		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
  	END;
  	END IF;
           

                
  END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_simdocuments(IN p_loginid character varying, IN p_orgid bigint, IN p_simid character varying, IN p_simdocs json, IN p_previousvalues json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
    
	DECLARE 
	V_OrgID 	BIGINT;
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	

	SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;
    
	IF (COALESCE(V_OrgID, '') <> '') THEN
	BEGIN
		IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
		BEGIN
			IF (V_OrgID = P_OrgId) THEN
			BEGIN
				IF EXISTS(SELECT 'X' FROM SimDetails WHERE SimID = P_SimID AND OrgId = P_OrgId LIMIT 1) THEN
				BEGIN
					IF (P_PreviousValues IS NULL) THEN
                    BEGIN
--						START TRANSACTION;                        
						DELETE FROM AssetDocuments WHERE AssetID = P_SimID;
--	
--						DROP TEMPORARY TABLE IF EXISTS TempSimDocs;
--						CREATE TEMPORARY TABLE TempSimDocs
--						SELECT UPPER(REPLACE(UUID(), '-','')) AS ASD_UUID, DocPath FROM LATERAL
--						(
-- SELECT (json_data->>')::VARCHAR(1000) AS DocPath
--						FROM (SELECT JSONB_PATH_QUERY(P_SimDocs::JSONB, "$[*]") json_data) t)jt; 

						DROP TABLE IF EXISTS TempSimDocs;

						CREATE TEMP TABLE TempSimDocs AS
						SELECT 
						    upper(replace(gen_random_uuid()::text,'-','')) AS ASD_UUID,
						    jsonb_array_elements_text(P_SimDocs::jsonb) AS DocPath;                           

						
						INSERT INTO AssetDocuments(ASD_UUID, AssetID, AssetDocType, AssetFileType, DocPath, CreatedBy, OrgID)
						SELECT ASD_UUID, P_SimID, 'SIM', 'SUPPORTING_DOCUMENTS', DocPath, P_LoginId, P_OrgId FROM TempSimDocs;

                        SELECT s.sts, s.msg INTO sts, msg, P_SimID AS simid FROM StatusMessage as s WHERE sm_Id = 1; 
						COMMIT;
                     END;
					ELSE 
					BEGIN  
--						DROP TEMPORARY TABLE IF EXISTS TempSimOldValues;
--						CREATE TEMPORARY TABLE TempSimOldValues
--                        OPEN cur3 FOR SELECT SimID, Emirates, SimActiveDate, SimIMEINo, SimPartner, SimMobileNum, ClientID
--                        FROM LATERAL
--						( SELECT
--												(json_data->>')::VARCHAR(100) AS SimID,
--											(json_data->>')::VARCHAR(50) AS Emirates,
--										(json_data->>')::VARCHAR(50) AS SimActiveDate,
--											(json_data->>')::VARCHAR(50) AS SimIMEINo,
--											(json_data->>')::VARCHAR(100) AS SimPartner,
--										(json_data->>')::VARCHAR(100) AS SimMobileNum,
--                               				(json_data->>')::VARCHAR(50) AS ClientID 
--						FROM (SELECT JSONB_PATH_QUERY(P_PreviousValues::JSONB, "$[*]") json_data) t) AS JT1;

						
						DROP TABLE IF EXISTS TempSimOldValues;

						CREATE TEMP TABLE TempSimOldValues AS
						SELECT *
						FROM jsonb_to_recordset(P_PreviousValues::jsonb) AS JT1(
						    SimID VARCHAR(100),
						    Emirates VARCHAR(50),
						    SimActiveDate VARCHAR(50),
						    SimIMEINo VARCHAR(50),
						    SimPartner VARCHAR(100),
						    SimMobileNum VARCHAR(100),
						    ClientID VARCHAR(50)
						);

						UPDATE SimDetails S 
						SET 
						SimID					= TS.SimID,
						Emirates				= TS.Emirates,
						SimActiveDate			= TS.SimActiveDate,
						SimIMEINo				= TS.SimIMEINo,
						SimPartner			= TS.SimPartner,
						SimMobileNum			= TS.SimMobileNum,
                        ClientID				= TS.ClientID
						FROM TempSimOldValues TS WHERE S.SimID = TS.SimID
						AND S.SimID = P_SimID AND S.OrgId = P_OrgId; 
          
						SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 2;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 36;
				END;
				END IF;
			END;
			ELSE 
			BEGIN
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
	END;
	END IF;
    


	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_SimDocuments', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_sub_clientdetail(IN p_loginid character varying, IN p_orgid bigint, IN p_client_uuid character varying, IN p_primaryclient_uuid character varying, IN p_clientname character varying, IN p_address character varying, IN p_add_inventory json, IN p_remove_inventory json, IN p_clientgroup_uuid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

        DECLARE
        V_OrgID                         BIGINT;
        V_Flag                          INT;
        V_Client_UUID           VARCHAR(50);
        V_OrgCode                       VARCHAR(50);
        V_Inventory_UUID        VARCHAR(50);
        v_handler_invoked TEXT;
        "ErrMsg" TEXT; -- Declared "ErrMsg" for exception handling
BEGIN

        SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Corrected for BIGINT type comparison
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgId) THEN
                        BEGIN
                                IF EXISTS(SELECT 'X' FROM PrimaryClientDetail WHERE PrimaryClient_UUID = P_PrimaryClient_UUID AND OrgId = P_OrgId AND RowStatus = 'A' LIMIT 1) THEN
                                BEGIN
                                        IF EXISTS(SELECT 'X' FROM ClientDetail WHERE ClientName = P_ClientName AND PrimaryClient_UUID = P_PrimaryClient_UUID
                                                                                        AND Client_UUID <> COALESCE(P_Client_UUID, '') AND OrgID = P_OrgID AND RowStatus = 'A'  LIMIT 1) THEN
                                        BEGIN
                                                IF EXISTS(SELECT 'X' FROM ClientDetail WHERE ClientName = P_ClientName
                                                                                        AND PrimaryClient_UUID = P_PrimaryClient_UUID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
                                                BEGIN
                                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 49;
                                                END;
                                                ELSE
                                                BEGIN
                                                        SELECT 400 AS s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 49;
                                                END;
                                                END IF;
                                        END;
                                        ELSE
                                        BEGIN

                                                IF(COALESCE(P_Client_UUID, '') = '') THEN
                                                BEGIN
                                                        V_Client_UUID := UPPER(REPLACE(UUID(), '-', ''));

                                                        INSERT INTO ClientDetail(Client_UUID, ClientName, PrimaryClient_UUID, ClientGroup_UUID,
                            							Address, Created, CreatedBy, OrgID)
                                                        VALUES
                                                        (V_Client_UUID, P_ClientName, P_PrimaryClient_UUID, P_ClientGroup_UUID,
                            							P_Address, CURRENT_TIMESTAMP, P_LoginID, P_OrgID);

                                                        V_Flag := 1;
                                                END;
                                                ELSE IF EXISTS(SELECT 'X' FROM ClientDetail WHERE Client_UUID = P_Client_UUID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
                                                BEGIN
                                                        SELECT Client_UUID INTO V_Client_UUID FROM ClientDetail WHERE Client_UUID = P_Client_UUID
                                                                                        AND PrimaryClient_UUID = P_PrimaryClient_UUID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1;

                                                        IF (COALESCE(V_Client_UUID, '') <> '') THEN
                                                        BEGIN

                                                                UPDATE ClientDetail
                                                                SET
                                                                ClientName                      = P_ClientName,
                                								ClientGroup_UUID        = P_ClientGroup_UUID,


                                                                Address                         = P_Address,

                                                                Updated                         = CURRENT_TIMESTAMP,
                                                                UpdatedBy                       = P_LoginID
                                                                WHERE Client_UUID = P_Client_UUID AND PrimaryClient_UUID = P_PrimaryClient_UUID;

                                                                V_Flag := 1;
                                                        END;
                                                        ELSE
                                                        BEGIN
                                                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 12;
                                                        END;
                                                        END IF;
                                                END;
                                                ELSE
                                                BEGIN
                                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 12;
                                                END;
                                                END IF;
                                                END IF;

                                                IF(V_Flag = 1) THEN
                                                BEGIN
                                                        IF(COALESCE(P_Client_UUID, '') <> '') THEN
                                                        BEGIN

                                                                DELETE FROM ClientInventoryDetail WHERE Client_UUID = COALESCE(V_Client_UUID, P_Client_UUID)
                                                                AND InventoryName IN (
								                                    SELECT value::VARCHAR(1000) -- Corrected JSON parsing
								                                    FROM jsonb_array_elements_text(P_Remove_Inventory::JSONB) AS value
								                                );
                                                        END;
                                                        END IF;

                                                        DROP TABLE IF EXISTS TempAddInventory;
                                                        -- Create temporary table explicitly with column definitions
                                                        CREATE TEMP TABLE TempAddInventory (
							                                ClientInventory_UUID VARCHAR(50),
							                                InventoryNames VARCHAR(5000)
							                            );

							                            -- Insert data into the temporary table, correcting JSON parsing
							                            INSERT INTO TempAddInventory (ClientInventory_UUID, InventoryNames)
							                            SELECT UPPER(REPLACE(UUID(), '-','')), value::VARCHAR(5000)
							                            FROM jsonb_array_elements_text(P_Add_Inventory::JSONB) AS value;
							
							                            -- Open cur5 to return the contents of the temporary table,
							                            -- ensuring UUIDs returned are the same as those inserted.
							                            SELECT ClientInventory_UUID, InventoryNames FROM TempAddInventory;

								                            IF EXISTS(SELECT 'X' FROM TempAddInventory WHERE InventoryNames IS NOT NULL) THEN
								                            BEGIN
                                                                INSERT INTO ClientInventoryDetail(ClientInventory_UUID, Client_UUID, InventoryName, Created, CreatedBy, OrgID)
                                                                SELECT ClientInventory_UUID, COALESCE(V_Client_UUID, P_Client_UUID), InventoryNames, CURRENT_TIMESTAMP, P_LoginID, P_OrgID
                                                                FROM TempAddInventory
                                                                WHERE InventoryNames NOT IN (SELECT InventoryName FROM ClientInventoryDetail WHERE Client_UUID = COALESCE(V_Client_UUID, P_Client_UUID));
								                            END;
								                            END IF;

                                                        SELECT sts, (CASE WHEN COALESCE(P_Client_UUID, '') = '' THEN 'Sub client created successfully'
                                                        ELSE CONCAT('Sub client ', Lower(msg)) END) AS msg, COALESCE(V_Client_UUID, P_Client_UUID) AS sub_client_id FROM StatusMessage as s WHERE sm_Id = 2;
                                                END;
                                                END IF;
--                                                COMMIT;
                                        END;
                    					END IF;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 78;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

    EXCEPTION -- EXCEPTION block must be at the end of the BEGIN...END block
            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                OPEN cur FOR
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Sub_ClientDetail', "ErrMsg");

                OPEN cur FOR
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_unassign_client_excel(IN p_loginid character varying, IN p_orgid bigint, IN p_employeeclients json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor, INOUT cur3 refcursor DEFAULT 'cur3'::refcursor, INOUT cur4 refcursor DEFAULT 'cur4'::refcursor, INOUT cur5 refcursor DEFAULT 'cur5'::refcursor, INOUT cur6 refcursor DEFAULT 'cur6'::refcursor, INOUT cur7 refcursor DEFAULT 'cur7'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

DECLARE
    V_OrgID BIGINT;
    V_Count_1 INT;
    V_Count_2 INT;
    V_ECD_ID BIGINT;
    V_ESH_ID BIGINT;
    V_EC_UUID VARCHAR(50);
    V_ES_UUID VARCHAR(50);
    V_Client_UUID VARCHAR(50);
    V_ProjectLiveDate VARCHAR(50);
    V_EmpClientID VARCHAR(50);
    V_UnAssignDate VARCHAR(50);
    V_AssignDate VARCHAR(50);
    V_Flag SMALLINT DEFAULT 0;
    V_StatusFlag SMALLINT DEFAULT 0;
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declared "ErrMsg" as it is used in EXCEPTION block

BEGIN

    SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Fixed: COALESCE(V_OrgID, '') <> '' to V_OrgID IS NOT NULL
        BEGIN
                IF EXISTS(SELECT 1 FROM OrgDetail WHERE OrgId = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                DROP  TABLE IF EXISTS TempEmployeeUnassignClients;
                                CREATE TEMP TABLE TempEmployeeUnassignClients AS -- Fixed: removed
                                SELECT JT.Employee_ID, JT.ClientUnassignDate, JT.ClientUnassignReason,
				                JT.StatusCode, JT.StatusSubCode, JT.SubCodeReason, JT.StatusDate, JT.LeftDate, JT.StartDate, JT.EndDate, JT.LastLiveDate, JT.StatusRemarks
				                FROM LATERAL
                                ( SELECT
                                          (json_data->>'Employee_ID')::VARCHAR(50) AS Employee_ID, -- Fixed JSON key
                                          (json_data->>'ClientUnassignDate')::VARCHAR(50) AS ClientUnassignDate, -- Fixed JSON key
                                          (json_data->>'ClientUnassignReason')::VARCHAR(50) AS ClientUnassignReason, -- Fixed JSON key
                                          (json_data->>'StatusCode')::VARCHAR(50) AS StatusCode, -- Fixed JSON key
                                          (json_data->>'StatusSubCode')::VARCHAR(50) AS StatusSubCode, -- Fixed JSON key
                                          (json_data->>'SubCodeReason')::VARCHAR(50) AS SubCodeReason, -- Fixed JSON key
                                          (json_data->>'StatusDate')::VARCHAR(50) AS StatusDate, -- Fixed JSON key
                                          (json_data->>'LeftDate')::VARCHAR(50) AS LeftDate, -- Fixed JSON key
                                          (json_data->>'StartDate')::VARCHAR(50) AS StartDate, -- Fixed JSON key
                                          (json_data->>'EndDate')::VARCHAR(50) AS EndDate, -- Fixed JSON key
                                          (json_data->>'LastLiveDate')::VARCHAR(50) AS LastLiveDate, -- Fixed JSON key
                                          (json_data->>'StatusRemarks')::VARCHAR(50) AS StatusRemarks -- Fixed JSON key
                					FROM (SELECT JSONB_PATH_QUERY(P_EmployeeClients::JSONB, '$[*]') AS json_data) t) AS JT;

                				DROP  TABLE IF EXISTS TempEmployeeUnassignClientsExcel;
                                CREATE TEMP TABLE TempEmployeeUnassignClientsExcel AS -- Fixed: OPEN cur2 FOR removed
                                SELECT * FROM
                  				(
                                        SELECT DISTINCT T.Employee_ID, T.ClientUnassignDate, T.ClientUnassignReason, T.StatusCode AS Status_Code,
                                        CASE WHEN T.StatusCode <> 'LIVE' THEN T.StatusSubCode ELSE NULL END AS Status_Sub_Code,
                                        CASE WHEN T.StatusCode = 'NOT_LIVE' AND T.StatusSubCode = 'LEFT' THEN T.LeftDate
                                        WHEN T.StatusCode = 'NOT_LIVE' AND T.StatusSubCode = 'VACATION' THEN T.StartDate ELSE T.StatusDate END AS Start_Date,
                                        CASE WHEN T.StatusCode = 'NOT_LIVE' AND T.StatusSubCode = 'VACATION' THEN T.EndDate ELSE NULL END AS End_Date,
                                        T.LastLiveDate AS Last_Live_Date, CASE WHEN T.StatusSubCode = 'OTHERS' THEN T.SubCodeReason ELSE NULL END AS Sub_Code_Reason,
                                        CASE WHEN T.StatusCode <> 'LIVE' THEN T.StatusRemarks ELSE NULL END AS Status_Remarks
                                        FROM TempEmployeeUnassignClients T
                                        LEFT JOIN Employee E ON E.EmpID = T.Employee_ID
                                        AND (COALESCE(E.PrimaryClient_UUID, '') <> '' OR COALESCE(E.Client_UUID, '') <> '' )
                                        WHERE E.OrgID = P_OrgID
                                        AND T.Employee_ID IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A')
                                )TE;

                                DROP TABLE IF EXISTS TempEmpClientDetailsExcel;
                                CREATE TEMP TABLE TempEmpClientDetailsExcel(employee_id VARCHAR(50), remarks VARCHAR(100));

                                INSERT INTO TempEmpClientDetailsExcel(employee_id, remarks)
                                SELECT COALESCE(Employee_ID, '') AS employee_id, 'Invalid EmployeeID' AS remarks
                                FROM TempEmployeeUnassignClients
                                WHERE Employee_ID NOT IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A');

                                INSERT INTO TempEmpClientDetailsExcel(employee_id, remarks)
                                SELECT COALESCE(Employee_ID, '') AS employee_id, 'No Client is assigned' AS remarks
                                FROM TempEmployeeUnassignClients
                                WHERE Employee_ID NOT IN (
                                SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A'
                                AND (COALESCE(PrimaryClient_UUID, '') <> '' OR COALESCE(Client_UUID, '') <> '' ));

                                UPDATE Employee E
                                SET
                                PrimaryClient_UUID      = NULL,
                                Client_UUID                     = NULL,
                                EmpClientID                     = NULL,
                                ProcessHeadID                   = NULL,
                                FleetCoordinatorID      = NULL,
                                ProjectLiveDate         = NULL,
                                StatusCode                              = TC.Status_Code,
                                StatusSubCode                   = CASE WHEN TC.Status_Code <> 'LIVE' THEN TC.Status_Sub_Code ELSE NULL END,
                                StatusRemarks                   = CASE WHEN TC.Status_Sub_Code <> 'LIVE' THEN TC.Status_Remarks ELSE NULL END,
                                Updated                         = NOW(), -- Fixed NOW(3) to NOW()
                                UpdatedBy                               = P_LoginID
				                FROM TempEmployeeUnassignClientsExcel TC -- Fixed UPDATE ... JOIN to UPDATE ... FROM
				                WHERE TC.Employee_ID = E.EmpID AND E.OrgID = P_OrgID;

				                UPDATE EmployeeClientDetails EC
				                                SET
				                                UnAssignDate            = TC.ClientUnassignDate,
				                                UnAssignedReason        = TC.ClientUnassignReason,
				                                Updated  = NOW(), -- Fixed CURRENT_TIMESTAMP to NOW() for consistency with other updates
				                                UpdatedBy                       = P_LoginID
				                FROM
				                (
                                        SELECT MAX(ECD_ID) AS Latest_ECD_ID, ECD.EmpID
                                        FROM EmployeeClientDetails ECD
                                        GROUP BY ECD.EmpID
                                ) AS Latest -- Fixed UPDATE ... JOIN to UPDATE ... FROM
                                INNER JOIN TempEmployeeUnassignClientsExcel TC ON TC.Employee_ID = Latest.EmpID
                                WHERE EC.ECD_ID = Latest.Latest_ECD_ID
                				AND EC.OrgID = P_OrgID AND EC.UnAssignDate IS NULL;

                                INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode, StartDate,
				                EndDate, LastLiveDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
				                                SELECT UPPER(REPLACE(gen_random_uuid()::TEXT, '-', '')), TE.Employee_ID, TE.Status_Code, TE.Status_Sub_Code, TE.Start_Date, -- Fixed UUID() to gen_random_uuid()::TEXT
				                TE.End_Date, TE.Last_Live_Date, TE.Sub_Code_Reason, TE.Status_Remarks, P_OrgID, P_LoginID FROM
				                (
                                        SELECT TE.Employee_ID, TE.Status_Code,
                                        CASE WHEN TE.Status_Code <> 'LIVE' THEN TE.Status_Sub_Code ELSE NULL END AS Status_Sub_Code,
                                        TE.Start_Date, TE.End_Date AS End_Date, TE.Last_Live_Date,
                                        CASE WHEN TE.Status_Sub_Code = 'OTHERS' THEN TE.Sub_Code_Reason ELSE NULL END AS Sub_Code_Reason,
                                        CASE WHEN TE.Status_Code <> 'LIVE' THEN TE.Status_Remarks ELSE NULL END AS Status_Remarks
                                        FROM TempEmployeeUnassignClientsExcel TE
                                        INNER JOIN Employee E ON E.EmpID = TE.Employee_ID AND E.OrgID = P_OrgID AND E.RowStatus = 'A'

                                        WHERE ((COALESCE(E.Client_UUID, '') <> '' AND TE.Status_Code <> 'PIPELINE')
                                        OR(COALESCE(E.Client_UUID, '') = '' AND TE.Status_Code <> 'LIVE'))
                                )TE
                                LEFT JOIN LATERAL -- Fixed "LATERAL" to LATERAL
                                (
                                        SELECT ESH_ID, EL.EmpID, StatusCode, StatusSubCode,
                                        StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks
                                        FROM EmployeeStatus_Logs EL
                                        WHERE EL.EmpID = TE.Employee_ID -- Assuming EmpID is NOT NULL
                                        ORDER BY EL.ESH_ID DESC LIMIT 1
                                )A ON TRUE -- Fixed 1=1 to TRUE
                                WHERE (COALESCE(A.StatusCode, '') = '') OR ((TE.Status_Code <> COALESCE(A.StatusCode, ''))
                                OR (TE.Status_Sub_Code <> COALESCE(A.StatusSubCode, ''))
                                OR (TE.Start_Date <> COALESCE(A.StartDate, ''))
                                OR (TE.End_Date <> COALESCE(A.EndDate, ''))
                                OR (TE.Last_Live_Date <> COALESCE(A.LastLiveDate, ''))
                                OR (TE.Sub_Code_Reason <> COALESCE(A.SubCodeReason, ''))
                                OR (TE.Status_Remarks <> COALESCE(A.StatusRemarks, '')));

                                UPDATE AssetDetails A
                				SET
                                StatusCode                      = CASE WHEN E.StatusCode = 'LIVE' THEN 'UTILIZED' ELSE 'NON_UTILIZED' END,
                                StatusSubCode                   = NULL,
                                StatusAssignDate                = CASE WHEN (E.StatusCode <> A.StatusCode) THEN CURRENT_DATE ELSE A.StatusAssignDate END,
                                LastUpdated                     = NOW(), -- Fixed NOW(3) to NOW()
                                UpdatedBy                               = P_LoginID
				                FROM Employee E -- Fixed UPDATE ... JOIN to UPDATE ... FROM
				                INNER JOIN TempEmployeeUnassignClientsExcel TEC ON E.EmpID = TEC.Employee_ID
				                WHERE A.EmpID = E.EmpID AND A.OrgID = P_OrgID;

                                INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, StatusCode, StatusSubCode,
                				StatusAssignDate, OrgID, CreatedBy)
                                SELECT UPPER(REPLACE(gen_random_uuid()::TEXT, '-', '')), A.AssetID, 'VEHICLE', A.StatusCode, A.StatusSubCode, -- Fixed UUID() to gen_random_uuid()::TEXT
                				CASE WHEN (COALESCE(AL.StatusCode, '') <> A.StatusCode) THEN CURRENT_DATE ELSE A.StatusAssignDate END, P_OrgID, P_LoginID
                                FROM AssetDetails A
                                INNER JOIN Employee E ON E.EmpID = A.EmpID
                                INNER JOIN TempEmployeeUnassignClientsExcel TEC ON E.EmpID = TEC.Employee_ID
                                LEFT JOIN LATERAL ( -- Rewritten to use LATERAL for fetching latest status log for comparison
                                        SELECT ASL.StatusCode, ASL.StatusSubCode, ASL.StatusAssignDate
                                        FROM AssetStatus_Logs ASL
                                        WHERE ASL.AssetID = A.AssetID
                                        ORDER BY ASL.ASL_ID DESC
                                        LIMIT 1
                                ) AL ON TRUE
                                WHERE A.OrgID = P_OrgID
                                AND ((COALESCE(AL.StatusCode, '') <> A.StatusCode) OR (COALESCE(AL.StatusSubCode, '') <> A.StatusSubCode));

                				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
--                                COMMIT;

                                SELECT employee_id, MIN(remarks) AS remarks
                                FROM TempEmpClientDetailsExcel
                                WHERE COALESCE(employee_id, '') <> ''
                                GROUP BY employee_id;
            			END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

EXCEPTION -- Moved EXCEPTION block to the end of the main BEGIN block

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_Unassign_Client_Excel', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_unassign_employee_archive_byid(IN p_loginid character varying, IN p_orgid bigint, IN p_empid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$

    DECLARE
    V_OrgID BIGINT;
    v_handler_invoked TEXT;
    "ErrMsg" TEXT;

BEGIN

    SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN
    BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgID) THEN
            BEGIN
                IF EXISTS(SELECT 'X' FROM Employee WHERE OrgID = P_OrgID AND EmpID = P_EmpID
                                AND RowStatus = 'A' AND StatusCode = 'LEFT' AND IsArchived = 1 LIMIT 1) THEN
                BEGIN

                    UPDATE Employee
                    SET
                    IsArchived = 0,
                    Updated = CURRENT_TIMESTAMP,
                    UpdatedBy = P_LoginID
                    WHERE OrgID = P_OrgID AND EmpID = P_EmpID AND RowStatus = 'A'
                    AND StatusCode = 'LEFT' AND IsArchived = 1;

                    UPDATE EmployeeArchived_Logs
                    SET
                    UnAssignDate = CURRENT_TIMESTAMP,
                    Updated = CURRENT_TIMESTAMP,
                    UpdatedBy = P_LoginID
                    WHERE (OrgID,EmpID) = (SELECT OrgID,EmpID EmployeeArchived_Logs WHERE OrgID = P_OrgID AND EmpID = P_EmpID AND UnAssignDate IS NULL
                    ORDER BY EAL_ID DESC LIMIT 1);

                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 154;
--                    COMMIT;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 34;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
    END;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_UnAssign_Employee_Archive_ByID', "ErrMsg");

        OPEN cur FOR
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_unassign_employee_clientdetail(IN p_loginid character varying, IN p_orgid bigint, IN p_empid character varying, IN p_unassigned_date character varying, IN p_unassigned_reason character varying, IN p_statuscode character varying, IN p_statussubcode character varying, IN p_statusstartdate character varying, IN p_statusenddate character varying, IN p_subcodereason character varying, IN p_statusremarks character varying, IN p_lastlivedate character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    V_OrgID BIGINT;
    V_ESH_ID INT;
    V_ES_UUID VARCHAR(50);
    V_StatusCode VARCHAR(50);
    V_StatusSubCode VARCHAR(50);
    V_StartDate VARCHAR(50);
    V_EndDate VARCHAR(50);
    V_LastLiveDate VARCHAR(50);
    V_SubCodeReason VARCHAR(300);
    V_StatusRemarks VARCHAR(300);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declare "ErrMsg" for use in exception block
BEGIN
    SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

    IF (V_OrgID IS NOT NULL) THEN
    BEGIN
        IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
        BEGIN
            IF (V_OrgID = P_OrgId) THEN
            BEGIN
                IF EXISTS(SELECT 'X' FROM Employee WHERE EmpID = P_EmpID AND OrgID = P_OrgID AND RowStatus = 'A' LIMIT 1) THEN
                BEGIN
                    IF EXISTS(SELECT 'X' FROM Employee WHERE EmpID = P_EmpID AND OrgID = P_OrgID
                                                    AND COALESCE(Client_UUID, '') <> '' AND RowStatus = 'A' LIMIT 1) THEN
                    BEGIN
                        IF NOT EXISTS(SELECT 'X' FROM EmpClientInventory_History WHERE COALESCE(ClientInventory_UUID, '') = '' AND EmpID = P_EmpID AND OrgID = P_OrgID )THEN
                        BEGIN

                            UPDATE Employee
                            SET
                            PrimaryClient_UUID  = NULL,
                            Client_UUID         = NULL,
                            EmpClientID         = NULL,
                            ProcessHeadID       = NULL,
                            FleetCoordinatorID  = NULL,
                            ProjectLiveDate     = NULL,
                            StatusCode          = P_StatusCode,
                            StatusSubCode       = CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusSubCode ELSE NULL END,
                            StatusRemarks       = CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusRemarks ELSE NULL END
                            WHERE EmpID = P_EmpID AND OrgID = P_OrgID;

                            -- Fix: UPDATE ... ORDER BY ... LIMIT is not PostgreSQL. Use subquery.
                            UPDATE EmployeeClientDetails
                            SET
                            UnAssignDate        = P_UnAssigned_Date,
                            UnAssignedReason    = P_UnAssigned_Reason,
                            Updated             = CURRENT_TIMESTAMP,
                            UpdatedBy           = P_LoginID
                            WHERE ECD_ID = (SELECT ECD_ID FROM EmployeeClientDetails
                                            WHERE EmpID = P_EmpID AND OrgID = P_OrgID
                                            ORDER BY ECD_ID DESC LIMIT 1);

                            SELECT StatusCode, StatusSubCode, StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks
                            INTO V_StatusCode, V_StatusSubCode, V_StartDate, V_EndDate, V_LastLiveDate, V_SubCodeReason, V_StatusRemarks
                            FROM EmployeeStatus_Logs WHERE EmpID = P_EmpID AND RowStatus = 'A' ORDER BY Created DESC LIMIT 1;

                            IF NOT EXISTS(SELECT 'X' FROM EmployeeStatus_Logs WHERE EmpID = P_EmpID AND RowStatus = 'A' LIMIT 1) THEN
                            BEGIN
                                V_ES_UUID := UPPER(REPLACE(gen_random_uuid()::text, '-', ''));

                                INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode,
                                StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
                                VALUES
                                (V_ES_UUID, P_EmpID, P_StatusCode,
                                CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusSubCode ELSE NULL END, P_StatusStartDate,
                                CASE WHEN P_StatusCode = 'NOT_LIVE' AND P_StatusSubCode = 'VACATION' THEN P_StatusEndDate ELSE NULL END,
                                P_LastLiveDate, CASE WHEN P_StatusSubCode = 'OTHERS' THEN P_SubCodeReason ELSE NULL END,
                                CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusRemarks ELSE NULL END, P_OrgID, P_LoginID);
                            END;
                            ELSE
                            BEGIN
                                -- Fix: Typo in original (COALESCE(V_LastLiveDate, '') <> P_SubCodeReason)
                                IF((COALESCE(V_StatusCode, '') <> P_StatusCode) OR (COALESCE(V_StatusSubCode, '') <> P_StatusSubCode)
                                OR (COALESCE(V_StartDate, '') <> P_StatusStartDate) OR (COALESCE(V_EndDate, '') <> P_StatusEndDate)
                                OR (COALESCE(V_LastLiveDate, '') <> P_LastLiveDate) OR (COALESCE(V_SubCodeReason, '') <> P_SubCodeReason)
                                OR (COALESCE(V_StatusRemarks, '') <> P_StatusRemarks)) THEN
                                BEGIN
                                    V_ES_UUID := UPPER(REPLACE(gen_random_uuid()::text, '-', ''));

                                    INSERT INTO EmployeeStatus_Logs(ES_UUID, EmpID, StatusCode, StatusSubCode,
                                    StartDate, EndDate, LastLiveDate, SubCodeReason, StatusRemarks, OrgID, CreatedBy)
                                    VALUES
                                    (V_ES_UUID, P_EmpID, P_StatusCode,
                                    CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusSubCode ELSE NULL END, P_StatusStartDate,
                                    CASE WHEN P_StatusCode = 'NOT_LIVE' AND P_StatusSubCode = 'VACATION' THEN P_StatusEndDate ELSE NULL END,
                                    P_LastLiveDate, CASE WHEN P_StatusSubCode = 'OTHERS' THEN P_SubCodeReason ELSE NULL END,
                                    CASE WHEN P_StatusCode <> 'LIVE' THEN P_StatusRemarks ELSE NULL END, P_OrgID, P_LoginID);
                                END;
                                END IF;
                            END;
                            END IF;

                            -- Fix: UPDATE ... LIMIT 1 is not PostgreSQL. Use subquery to preserve "update at most one" behavior.
                            UPDATE AssetDetails
                            SET
                            StatusCode          = CASE WHEN P_StatusCode = 'LIVE' THEN 'UTILIZED' ELSE 'NON_UTILIZED' END,
                            StatusSubCode       = NULL,
                            StatusAssignDate    = CASE WHEN (COALESCE(V_StatusCode, '') <> P_StatusCode) THEN CURRENT_DATE ELSE StatusAssignDate END,
                            LastUpdated         = CURRENT_TIMESTAMP,
                            UpdatedBy           = P_LoginID
                            WHERE ctid = (SELECT ctid FROM AssetDetails WHERE OrgID = P_OrgID AND EmpID = P_EmpID LIMIT 1);

                            -- Fix: INSERT ... SELECT ... ORDER BY ... LIMIT.
                            -- Used LATERAL JOIN to get the latest log for each asset, enabling multiple inserts if multiple assets changed status.
                            INSERT INTO AssetStatus_Logs(ASL_UUID, AssetID, AssetType, StatusCode, StatusSubCode,
                                                        StatusAssignDate, OrgID, CreatedBy)
                            SELECT
                                UPPER(REPLACE(gen_random_uuid()::text, '-', '')),
                                AD.AssetID,
                                'VEHICLE',
                                AD.StatusCode,
                                AD.StatusSubCode,
                                CURRENT_DATE, -- For a new log entry, it's typically the current date
                                P_OrgID,
                                P_LoginID
                            FROM AssetDetails AD
                            LEFT JOIN LATERAL (
                                SELECT AL_sub.StatusCode, AL_sub.StatusSubCode
                                FROM AssetStatus_Logs AL_sub
                                WHERE AL_sub.AssetID = AD.AssetID
                                ORDER BY AL_sub.ASL_ID DESC
                                LIMIT 1
                            ) AS LatestLog ON TRUE
                            WHERE AD.OrgID = P_OrgID
                              AND AD.EmpID = P_EmpID
                              AND (
                                    COALESCE(AD.StatusCode, '') <> COALESCE(LatestLog.StatusCode, '')
                                    OR COALESCE(AD.StatusSubCode, '') <> COALESCE(LatestLog.StatusSubCode, '')
                                  );

                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 103;
                            COMMIT;
                        END;
                        ELSE
                        BEGIN
                            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 112;
                        END;
                        END IF;
                    END;
                    ELSE
                    BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 109;
                    END;
                    END IF;
                END;
                ELSE
                BEGIN
                    SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_ID = 34;
                END;
                END IF;
            END;
            ELSE
            BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
            END;
            END IF;
        END;
        ELSE
        BEGIN
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
        END;
        END IF;
    END;
    ELSE
    BEGIN
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
    END;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur for
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_UnAssign_Employee_ClientDetail', "ErrMsg");

        OPEN cur for
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_unassign_pre_employee_archive_byid(IN p_loginid character varying, IN p_orgid bigint, IN p_processid character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor, INOUT cur3 refcursor DEFAULT 'cur3'::refcursor, INOUT cur4 refcursor DEFAULT 'cur4'::refcursor, INOUT cur5 refcursor DEFAULT 'cur5'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

DECLARE
    V_OrgID                             BIGINT;
    V_ProcessID                         VARCHAR(50);
    V_Visa_LeftStageID          VARCHAR(50);
    V_DL_LeftStageID            VARCHAR(50);
    v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declared for use in exception handler

BEGIN

        SELECT OrgID INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Corrected for BIGINT type comparison
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                SELECT ProcessID, LeftStageID INTO V_ProcessID, V_Visa_LeftStageID FROM Pre_VisaDetails
                WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID AND EmpID IS NULL AND IsArchived = 1 LIMIT 1;

                                SELECT LeftStageID INTO V_DL_LeftStageID
                FROM Pre_DrivingLicense WHERE OrgID = P_OrgID AND ProcessID = V_ProcessID LIMIT 1;

                                IF ((COALESCE(V_Visa_LeftStageID , '') <> '') OR (COALESCE(V_DL_LeftStageID , '') <> '')) THEN
                                BEGIN

                                        UPDATE Pre_VisaDetails
                                        SET
                                        IsArchived      = 0,
                                        Updated         = CURRENT_TIMESTAMP,
                                        UpdatedBy       = P_LoginID
                                        WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID AND IsArchived = 1;

                                        -- Rewritten to support PostgreSQL's UPDATE with ORDER BY/LIMIT
                                        UPDATE Pre_EmployeeArchived_Logs
                                        SET
                                        UnAssignDate    = CURRENT_TIMESTAMP,
                                        Updated                 = CURRENT_TIMESTAMP,
                                        UpdatedBy               = P_LoginID
                                        WHERE PAL_ID = (
                                                SELECT PAL_ID
                                                FROM Pre_EmployeeArchived_Logs
                                                WHERE OrgID = P_OrgID AND ProcessID = P_ProcessID AND UnAssignDate IS NULL
                                                ORDER BY PAL_ID DESC
                                                LIMIT 1
                                        );

                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 154;
                                        COMMIT;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 123;
                                END;
                                END IF;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        OPEN cur for
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;
--        ROLLBACK; -- Added rollback in case of error
    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_UnAssign_Pre_Employee_Archive_ByID', "ErrMsg");
        OPEN cur for
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;
--        ROLLBACK; -- Added rollback in case of error
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_unassign_sim_excel(IN p_loginid character varying, IN p_orgid bigint, IN p_unassignsims json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

DECLARE
    V_OrgID BIGINT;
    V_Count_1 INT;
    V_Count_2 INT;
    V_Flag  SMALLINT DEFAULT 0;
    V_StatusFlag SMALLINT DEFAULT 0;
    v_handler_invoked TEXT; -- Declared to replace the undeclared '"ErrMsg"' for error messages

BEGIN

        SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginID LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Corrected type comparison for BIGINT, checks if OrgId was found
        BEGIN
                IF EXISTS(SELECT 1 FROM OrgDetail WHERE OrgId = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                DROP TABLE IF EXISTS TempUnAssigningSimExcel;
                                CREATE TEMP TABLE TempUnAssigningSimExcel AS -- Corrected syntax: CREATE TEMPORARY TABLE AS SELECT
                                SELECT
                                        (json_data->>'Employee_ID')::VARCHAR(50) AS Employee_ID, -- Corrected JSON key extraction
                                        (json_data->>'UnAssign_Date')::VARCHAR(50) AS UnAssign_Date -- Corrected JSON key extraction
                                FROM (SELECT JSONB_PATH_QUERY(P_UnAssignSims::JSONB, '$[*]') AS json_data) AS t; -- Removed LATERAL as not strictly necessary here



                                DROP TABLE IF EXISTS TempEmployeeUnassignDetailsExcel;
                                CREATE TEMP TABLE TempEmployeeUnassignDetailsExcel(employee_id VARCHAR(50), remarks VARCHAR(100));
                                INSERT INTO TempEmployeeUnassignDetailsExcel(employee_id, remarks)
                                SELECT Employee_ID, 'Invalid EmployeeID' FROM TempUnAssigningSimExcel
                                WHERE Employee_ID NOT IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A');

                                INSERT INTO TempEmployeeUnassignDetailsExcel(employee_id, remarks)
                                SELECT T.Employee_ID, 'This employee has no sims to unassign' AS msg
                                FROM TempUnAssigningSimExcel T
                                WHERE T.Employee_ID NOT IN (SELECT EmpID FROM SimDetails WHERE EmpID IS NOT NULL AND OrgID = P_OrgID); -- Added EmpID IS NOT NULL for robust NOT IN behavior



                                DROP  TABLE IF EXISTS TempSimUnAssignExcel;
                                CREATE TEMP TABLE TempSimUnAssignExcel AS -- Corrected syntax: CREATE TEMPORARY TABLE AS SELECT
                                SELECT TE.Employee_ID, TE.UnAssign_Date, EM.EAH_ID, EM.AssetID, EM.EmpID AS EM_EmpID, EM.AssignLocation, EM.AssignDate FROM
                                (
                                        SELECT DISTINCT T.Employee_ID, T.UnAssign_Date
                                        FROM TempUnAssigningSimExcel T
                                        INNER JOIN SimDetails S ON S.EmpID = T.Employee_ID
                                        WHERE S.OrgID = P_OrgID AND S.EmpID IS NOT NULL AND
                                        T.Employee_ID IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A')

                                )TE
                                LEFT JOIN LATERAL
                                (
                                        SELECT EAH_ID, AssetID, EmpID, AssignLocation, AssignDate
                                        FROM EmployeeAsset_History ES
                                        WHERE ES.OrgID = P_OrgID AND ES.UnAssignDate IS NULL
                                        AND ES.EmpID = TE.Employee_ID
                                        ORDER BY ES.Created DESC LIMIT 1
                                )EM
                                ON 1=1;

                                UPDATE SimDetails S
                                SET
                                EmpID                   = NULL,
                                AssignLocation  = NULL,
                                AssignDate              = NULL
                                FROM TempSimUnAssignExcel TS WHERE TS.EM_EmpID = S.EmpID -- Used aliased EM_EmpID from temp table
                                AND S.OrgID = P_OrgID AND S.EmpID IS NOT NULL;

                                UPDATE EmployeeAsset_History ES
                                SET
                                UnAssignDate = TS.UnAssign_Date::TIMESTAMP, -- Cast VARCHAR to TIMESTAMP type
                                Updated         = NOW(), -- Corrected NOW(3) to NOW()
                                ES.UpdatedBy    = P_LoginId
                                FROM TempSimUnAssignExcel TS WHERE TS.EAH_ID = ES.EAH_ID
                                AND ES.OrgID = P_OrgID AND ES.AssetType = 'SIM' AND ES.UnAssignDate IS NULL;

                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
--                                COMMIT;

                                OPEN cur2 FOR SELECT employee_id, MIN(remarks) AS remarks
                                FROM TempEmployeeUnassignDetailsExcel
                                GROUP BY employee_id;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 37;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

EXCEPTION -- Exception block moved to the correct position at the end of the main BEGIN block
    WHEN NO_DATA_FOUND THEN
        v_handler_invoked := 'No data found';
        OPEN cur for
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;
    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS v_handler_invoked = MESSAGE_TEXT; -- Use declared variable v_handler_invoked
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_UnAssign_Sim_Excel', v_handler_invoked);
        OPEN cur for
        SELECT s.sts, s.msg INTO sts, msg, v_handler_invoked AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_unassign_vehicle_excel(IN p_loginid character varying, IN p_orgid bigint, IN p_unassignvehicles json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor, INOUT cur3 refcursor DEFAULT 'cur3'::refcursor, INOUT cur4 refcursor DEFAULT 'cur4'::refcursor, INOUT cur5 refcursor DEFAULT 'cur5'::refcursor, INOUT cur6 refcursor DEFAULT 'cur6'::refcursor, INOUT cur7 refcursor DEFAULT 'cur7'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

        DECLARE V_OrgID                                 BIGINT;
    V_Count_1                           INT;
    V_Count_2                           INT;
    V_Flag                                      SMALLINT DEFAULT 0;
    V_StatusFlag                        SMALLINT DEFAULT 0;
        v_handler_invoked TEXT;
    "ErrMsg" TEXT; -- Declared "ErrMsg" as it is used in the exception handler

BEGIN

        SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_LoginId LIMIT 1;

        IF (V_OrgID IS NOT NULL) THEN -- Fixed: Changed COALESCE(V_OrgID, '') <> '' to V_OrgID IS NOT NULL for type compatibility
        BEGIN
                IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgID LIMIT 1) THEN
                BEGIN
                        IF (V_OrgID = P_OrgID) THEN
                        BEGIN
                                DROP TABLE IF EXISTS TempUnAssigningVehicleExcel;
                                CREATE TEMP TABLE TempUnAssigningVehicleExcel AS -- Fixed: Removed 'OPEN cur FOR' and used 'AS SELECT' for temporary table creation
                                SELECT JT.Employee_ID, JT.UnAssign_Date
                				FROM LATERAL
                                ( SELECT
                                        (json_data->>'Employee_ID')::VARCHAR(50) AS Employee_ID, -- Fixed: Added missing JSON key 'Employee_ID'
                                        (json_data->>'UnAssign_Date')::VARCHAR(50) AS UnAssign_Date -- Fixed: Added missing JSON key 'UnAssign_Date'
                                  FROM (SELECT JSONB_PATH_QUERY(P_UnAssignVehicles::JSONB, '$[*]') AS json_data) t) AS JT;


                                        DROP  TABLE IF EXISTS TempEmployeeUnassignDetailsExcel;
                                        CREATE TEMP TABLE TempEmployeeUnassignDetailsExcel(employee_id VARCHAR(50), remarks VARCHAR(100));
                                        INSERT INTO TempEmployeeUnassignDetailsExcel(employee_id, remarks)
                                        SELECT Employee_ID, 'Invalid EmployeeID' FROM TempUnAssigningVehicleExcel
                                        WHERE Employee_ID NOT IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A');

                                        INSERT INTO TempEmployeeUnassignDetailsExcel(employee_id, remarks)
                                        SELECT T.Employee_ID, 'This employee has no vehicles to unassign' AS msg
                                        FROM TempUnAssigningVehicleExcel T
                    					WHERE Employee_ID NOT IN (SELECT COALESCE(EmpID, '') FROM AssetDetails WHERE OrgID = P_OrgID);



                                        DROP TABLE IF EXISTS TempVehicleUnAssignExcel;
                                        CREATE TEMP TABLE TempVehicleUnAssignExcel AS -- Fixed: Removed 'OPEN cur2 FOR' and used 'AS SELECT' for temporary table creation
					                    SELECT * FROM
					                    (
					                        SELECT DISTINCT T.Employee_ID, T.UnAssign_Date
					                        FROM TempUnAssigningVehicleExcel T
					                        INNER JOIN AssetDetails A ON A.EmpID = T.Employee_ID
					                        WHERE A.OrgID = P_OrgID AND A.EmpID IS NOT NULL AND
					                        T.Employee_ID IN (SELECT EmpID FROM Employee WHERE OrgID = P_OrgID AND RowStatus = 'A')
					
					                    )TE
					                    LEFT JOIN LATERAL
					                    (
					                                                SELECT EAH_ID, AssetID, EmpID, AssignLocation, AssignDate
					                                                FROM EmployeeAsset_History EA
					                                                WHERE EA.OrgID = P_OrgID AND EA.UnAssignDate IS NULL
					                        AND EA.EmpID = TE.Employee_ID
					                        ORDER BY EA.Created DESC LIMIT 1
					                    )EM
					                    ON 1=1;

                                        UPDATE AssetDetails A
                                        SET
					                    StatusCode          = 'IDLE',
					                    StatusSubCode       = 'READY_TO_ASSIGN',
                                        EmpID               = NULL,
                                        AssignLocation  	= NULL,
                                        AssignDate         	= NULL
                                        FROM TempVehicleUnAssignExcel TA WHERE TA.EmpID = A.EmpID
                                        AND A.OrgID = P_OrgID AND A.EmpID IS NOT NULL;

                                        UPDATE EmployeeAsset_History EA
                                        SET
                                        UnAssignDate = TA.UnAssign_Date,
                                        Updated      = NOW(), -- Fixed: Changed NOW(3) to NOW()
                                        EA.UpdatedBy    = P_LoginId -- Fixed: Removed extraneous '3)' and corrected syntax
                                        FROM TempVehicleUnAssignExcel TA WHERE TA.EAH_ID = EA.EAH_ID
                                        AND EA.OrgID = P_OrgID AND EA.AssetType = 'VEHICLE' AND EA.UnAssignDate IS NULL;

                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 1;
--                                        COMMIT;

                                        SELECT employee_id, MIN(remarks) AS remarks
                                        FROM TempEmployeeUnassignDetailsExcel
                                        GROUP BY employee_id;
                                END;
                                ELSE
                                BEGIN
                                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 37;
                                END;
                                END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
        END;
        END IF;

        EXCEPTION -- Fixed: Moved EXCEPTION block to the end of the main BEGIN block

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_UnAssign_Vehicle_Excel', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_userdetail(IN p_username character varying, IN p_displayname character varying, IN p_userpassword character varying, IN p_contactnumber character varying, IN p_orgid bigint, IN p_userid character varying, IN p_createdby character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null, INOUT cur2 refcursor DEFAULT 'cur2'::refcursor, INOUT cur3 refcursor DEFAULT 'cur3'::refcursor, INOUT cur4 refcursor DEFAULT 'cur4'::refcursor, INOUT cur5 refcursor DEFAULT 'cur5'::refcursor, INOUT cur6 refcursor DEFAULT 'cur6'::refcursor, INOUT cur7 refcursor DEFAULT 'cur7'::refcursor)
 LANGUAGE plpgsql
AS $procedure$

        DECLARE
        V_UserID        VARCHAR(50);
        V_RoleID        VARCHAR(50);
        V_UserType      INT;
        V_OrgCode       VARCHAR(50);
        v_handler_invoked TEXT;
        "ErrMsg" TEXT; -- Declare "ErrMsg" for use in the exception block

BEGIN

        IF(COALESCE(P_UserID, '') = '') THEN
        BEGIN
                IF NOT EXISTS(SELECT 'X' FROM UserDetail WHERE UserName = P_UserName LIMIT 1) THEN
                BEGIN
                        IF NOT EXISTS(SELECT 'X' FROM UserDetail WHERE ContactNumber = P_ContactNumber LIMIT 1) THEN
                        BEGIN
                                V_UserID := UPPER(REPLACE(UUID()::TEXT, '-', ''));

                                SELECT RoleID INTO V_RoleID FROM OrgDetail
                                WHERE OrgID = P_OrgID LIMIT 1;

                                INSERT INTO UserDetail(UserID, UserName, UserType, DisplayName, UserPassword, ContactNumber, CreatedBy,
                				OrgID, RoleID)
                                VALUES
                				(V_UserID, P_UserName, 2, P_DisplayName, P_UserPassword, P_ContactNumber, P_CreatedBy, P_OrgID, V_RoleID);

                				SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;

                                SELECT s.sts, s.msg INTO sts, msg, P_OrgID AS orgid, V_OrgCode AS orgcode, V_UserID AS userid FROM StatusMessage as s WHERE sm_id = 1;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 18;
                        END;
                        END IF;
                END;
                ELSE
                BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 17;
                END;
                END IF;
        END;
        ELSE
        BEGIN
                IF NOT EXISTS (SELECT 'X' FROM UserDetail WHERE UserName = P_UserName AND UserID <> P_UserID LIMIT 1) THEN
        BEGIN
                        IF NOT EXISTS (SELECT 'X' FROM UserDetail WHERE ContactNumber = P_ContactNumber AND UserID <> P_UserID LIMIT 1) THEN
                        BEGIN
                                SELECT JSON_AGG(JSON_BUILD_OBJECT('UserID', UserID, 'UserName', UserName,
                                'DisplayName', DisplayName, 'ContactNumber', ContactNumber)) AS userdetails
                                FROM UserDetail
                                WHERE UserID = P_UserID;

                                UPDATE UserDetail
                                SET UserName                            = P_UserName,
                                        DisplayName                             = P_DisplayName,
                                        ContactNumber                   = P_ContactNumber
                                WHERE UserID                            = P_UserID;

                				SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;

                                SELECT s.sts, s.msg INTO sts, msg, P_OrgID AS orgid, V_OrgCode AS orgcode, P_UserID AS userid FROM StatusMessage as s WHERE sm_id = 2;
                        END;
                        ELSE
                        BEGIN
                                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 18;
                        END;
                        END IF;
        END;
        ELSE
        BEGIN
                        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 17;
        END;
        END IF;
        END;
    END IF;

EXCEPTION -- The EXCEPTION block must come after the main procedure body within the outermost BEGIN-END block
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        Open cur for
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_UserDetail', "ErrMsg");

        Open cur for
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;

END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_userdetail_core(IN p_username character varying, IN p_displayname character varying, IN p_userpassword character varying, IN p_contactnumber character varying, IN p_orgid bigint, IN p_userid character varying, IN p_createdby character varying, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
DECLARE
    V_UserID          VARCHAR(50);
    V_RoleID          VARCHAR(50);
    V_OrgCode         VARCHAR(50);
    V_EmpID           VARCHAR(50);
    V_IsCreate        BOOLEAN DEFAULT FALSE;
    v_handler_invoked TEXT; -- Declared but unused in original, keeping as per rule.
    "ErrMsg"                TEXT; -- Declared for use in exception handler.
BEGIN
    IF (COALESCE(P_UserID, '') = '') THEN
        V_IsCreate := TRUE;

        IF NOT EXISTS (SELECT 'X' FROM UserDetail WHERE UserName = P_UserName LIMIT 1) THEN
            IF NOT EXISTS (SELECT 'X' FROM UserDetail WHERE ContactNumber = P_ContactNumber LIMIT 1) THEN
                SELECT RoleID, OrgCode INTO V_RoleID, V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;

                V_UserID := UPPER(REPLACE(gen_random_uuid()::TEXT, '-', ''));

                INSERT INTO UserDetail(UserID, UserName, RoleType, UserType, DisplayName, UserPassword, ContactNumber, CreatedBy, OrgID, RoleID)
                VALUES(V_UserID, P_UserName, 2, 2, P_DisplayName, P_UserPassword, P_ContactNumber, P_CreatedBy, P_OrgID, V_RoleID);

                SELECT MAX(EmpID) INTO V_EmpID FROM Employee WHERE OrgID = P_OrgID AND EmpID LIKE V_OrgCode || '%';

                IF (COALESCE(V_EmpID, '') = '') THEN
                    V_EmpID := V_OrgCode || '0001';
                ELSE
                    V_EmpID := V_OrgCode || LPAD(CAST(SUBSTR(V_EmpID, -4) AS INTEGER) + 1, 4, '0');
                END IF;

                INSERT INTO Employee(Emp_UUID, EmpID, Ename, EmailID, Permanent_ContactNo, OrgID, Created, CreatedBy, RowStatus, Is_white_collar, RoleType)
                VALUES(gen_random_uuid(), V_EmpID, P_DisplayName, P_UserName, P_ContactNumber, P_OrgID, CURRENT_TIMESTAMP, P_CreatedBy, 'A', TRUE, 2);

                SELECT s.sts, s.msg INTO sts, msg, P_OrgID AS orgid, V_OrgCode AS orgcode, V_UserID AS userid FROM StatusMessage as s WHERE sm_id = 1;
                SELECT V_EmpID AS employee_id;
            ELSE
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 18;
            END IF;
        ELSE
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 17;
        END IF;
    ELSE
        IF NOT EXISTS (SELECT 'X' FROM UserDetail WHERE UserName = P_UserName AND UserID <> P_UserID LIMIT 1) THEN
            IF NOT EXISTS (SELECT 'X' FROM UserDetail WHERE ContactNumber = P_ContactNumber AND UserID <> P_UserID LIMIT 1) THEN
                SELECT json_agg(json_build_object( 'UserID', UserID, 'UserName', UserName,
                'DisplayName', DisplayName, 'ContactNumber', ContactNumber)) AS userdetails
                FROM UserDetail
                WHERE UserID = P_UserID;

                UPDATE UserDetail
                SET
                UserName      = P_UserName,
                DisplayName   = P_DisplayName,
                ContactNumber = P_ContactNumber
                WHERE UserID = P_UserID;

                SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;

                SELECT s.sts, s.msg INTO sts, msg, P_OrgID AS orgid, V_OrgCode AS orgcode, P_UserID AS userid FROM StatusMessage as s WHERE sm_id = 2;
            ELSE
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 18;
            END IF;
        ELSE
            SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 17;
        END IF;
    END IF;

--    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        "ErrMsg" := 'No data found';
        -- If NO_DATA_FOUND happens before any cursor is opened, cur will be undefined.
        -- Assuming NO_DATA_FOUND here refers to specific SELECT INTO statements.
        -- If it's a general handler, it should be robust. For now, matching original intent.
        OPEN cur for
        SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

    WHEN OTHERS THEN
        GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
        INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
        VALUES ('Insert_UserDetail_Core', "ErrMsg");

        -- If an OTHERS exception occurs, `cur` might not have been opened yet or might be invalid.
        -- Opening it here for consistency with original logic, assuming it's meant to convey error.
        OPEN cur for
        SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
        FROM StatusMessage as s
        WHERE sm_id = 11;
END;
$procedure$
;

CREATE OR REPLACE PROCEDURE public.sp_insert_userdetail_logo(IN p_loginid character varying, IN p_orgid bigint, IN p_userid character varying, IN p_userimagepath character varying, IN p_previousvalues json, INOUT sts int DEFAULT 200,INOUT msg varchar(100) default 'Success',INOUT "ErrMsg" text default null)
 LANGUAGE plpgsql
AS $procedure$
  
	DECLARE V_OrgID 			BIGINT;
    V_OrgCode			VARCHAR(50);
    V_UserImagePath		VARCHAR(300);
	v_handler_invoked TEXT;
	"ErrMsg" text;

BEGIN
    
	

	IF EXISTS(SELECT 'X' FROM UserDetail WHERE UserID = P_LoginId AND UserType = 1 LIMIT 1) THEN
	BEGIN
		SELECT OrgId INTO V_OrgID FROM UserDetail WHERE UserID = P_UserID LIMIT 1;
    
		IF (COALESCE(V_OrgID, '') <> '') THEN
		BEGIN
			IF EXISTS(SELECT 'X' FROM OrgDetail WHERE OrgId = P_OrgId LIMIT 1) THEN
			BEGIN
				IF (V_OrgID = P_OrgId) THEN
				BEGIN     
					SELECT OrgCode INTO V_OrgCode FROM OrgDetail WHERE OrgID = P_OrgID LIMIT 1;
				
					IF (P_PreviousValues IS NULL) THEN
					BEGIN 
						SELECT UserImagePath INTO V_UserImagePath FROM UserDetail WHERE UserID = P_UserID LIMIT 1;
						
--						SQL_SAFE_UPDATES := 0;					
						UPDATE UserDetail
						SET UserImagePath = P_UserImagePath
						WHERE UserID = P_UserID;
							
						SELECT sts, (CASE WHEN COALESCE(V_UserImagePath, '') = '' THEN msg ELSE 'Updated Successfully' END) AS msg, 
						P_OrgID AS orgid, V_OrgCode AS orgcode
						FROM StatusMessage as s WHERE sm_Id = 1;
					END;
					ELSE 
					BEGIN
						DROP TABLE IF EXISTS TempUserOldValues;
						CREATE TEMPORARY TABLE TempUserOldValues
						AS SELECT UserID, UserName, DisplayName, ContactNumber FROM LATERAL
						( SELECT
									(json_data->>')::VARCHAR(64) AS UserID,
							 		(json_data->>')::VARCHAR(256) AS UserName,
									(json_data->>')::VARCHAR(100) AS DisplayName,
									(json_data->>')::VARCHAR(100) AS ContactNumber
							FROM (SELECT JSONB_PATH_QUERY(P_PreviousValues::JSONB, "$[*]") json_data) t) AS JT1;
						
						UPDATE UserDetail U
						SET 
						UserName 				= JT.UserName, 				
						DisplayName			= JT.DisplayName,			
						ContactNumber			= JT.ContactNumber
						FROM TempUserOldValues JT WHERE U.UserID = JT.UserID 
						AND U.UserID = P_UserID;   
				
						SELECT s.sts, s.msg INTO sts, msg, P_OrgID AS orgid, V_OrgCode AS orgcode FROM StatusMessage as s WHERE sm_Id = 2;
					END;
					END IF;
				END;
				ELSE 
				BEGIN
					SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 19;
				END;
				END IF;
			END;
			ELSE 
			BEGIN 
				SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 20;
			END;
			END IF;
		END;
		ELSE 
		BEGIN 
			SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 5;
		END;
		END IF;
	END;
	ELSE 
	BEGIN 
		SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_Id = 23;
	END;
	END IF;
	
	EXCEPTION

            WHEN NO_DATA_FOUND THEN
                "ErrMsg" := 'No data found';
                Open cur for
                SELECT s.sts, s.msg INTO sts, msg FROM StatusMessage as s WHERE sm_id = 11;

            WHEN OTHERS THEN
                GET STACKED DIAGNOSTICS "ErrMsg" = MESSAGE_TEXT;
                INSERT INTO ErrorMsg (StoredProcedureName, Error_Msg)
                VALUES ('Insert_UserDetail_Logo', "ErrMsg");

                Open cur for
                SELECT s.sts, s.msg INTO sts, msg, "ErrMsg" AS ErrMsg
                FROM StatusMessage as s
                WHERE sm_id = 11;
    
    

END;
$procedure$
;