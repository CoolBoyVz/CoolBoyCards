--Lady LaMoon
local s,id=GetID()

function s.initial_effect(c)
	--Effect 1: If there are only LIGHT monsters in your GY (min. 2):
	--You can Special Summon this card from your hand in Attack Position.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--Effect 2: You can target 1 Level 5 or lower LIGHT monster in your GY;
	--Special Summon it, and if you do, make 1 monster on the field lose up to 2 Levels,
	--then immediately after this effect resolves, you can Fusion, Synchro, or Xyz Summon
	--1 monster using monsters you control.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.gy_sptg)
	e2:SetOperation(s.gy_spop)
	c:RegisterEffect(e2)
end

--Effect 1: Only LIGHT monsters in your GY (min. 2)
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_GRAVE,0,nil,TYPE_MONSTER)
	return #g>=2 and not g:IsExists(aux.NOT(Card.IsAttribute),1,nil,ATTRIBUTE_LIGHT)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_ATTACK)
	end
end

--Effect 2: Target 1 Level 5 or lower LIGHT monster in GY
function s.gyfilter(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:HasLevel() and c:IsLevelBelow(5)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.lvfilter(c)
	return c:IsFaceup() and c:HasLevel() and c:IsLevelAbove(2)
end
function s.fusfilter(c,e,tp,m)
	return c:IsType(TYPE_FUSION) and c:CheckFusionMaterial(m,nil,tp)
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
end
function s.synfilter(c,tp)
	return c:IsType(TYPE_SYNCHRO) and c:IsSynchroSummonable(nil)
end
function s.xyzfilter(c,tp)
	return c:IsType(TYPE_XYZ) and c:IsXyzSummonable(nil)
end
function s.gy_sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.gyfilter(chkc,e,tp) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(s.gyfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.gyfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	if Duel.SetPossibleOperationInfo then
		Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	end
end
function s.gy_spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if not (tc and tc:IsRelateToEffect(e)) then return end
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		--Make 1 monster on the field lose up to 2 Levels
		local lg=Duel.GetMatchingGroup(s.lvfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		if #lg>0 then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
			local lc=lg:Select(tp,1,1,nil):GetFirst()
			if lc then
				local max_dec=math.min(2,lc:GetLevel()-1)
				local dec=max_dec==1 and 1 or Duel.AnnounceNumber(tp,1,2)
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_UPDATE_LEVEL)
				e1:SetValue(-dec)
				e1:SetReset(RESET_EVENT|RESETS_STANDARD)
				lc:RegisterEffect(e1)
			end
		end
		--Then you can Fusion, Synchro, or Xyz Summon 1 monster using monsters you control
		local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
		local b_fus=Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg)
		local b_syn=Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_EXTRA,0,1,nil,tp)
		local b_xyz=Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil,tp)
		if (b_fus or b_syn or b_xyz) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then --str4 in .cdb
			local ops={}
			local opval={}
			if b_fus then
				table.insert(ops,aux.Stringid(id,4)) --str5
				table.insert(opval,1)
			end
			if b_syn then
				table.insert(ops,aux.Stringid(id,5)) --str6
				table.insert(opval,2)
			end
			if b_xyz then
				table.insert(ops,aux.Stringid(id,6)) --str7
				table.insert(opval,3)
			end
			local op=opval[Duel.SelectOption(tp,table.unpack(ops))+1]
			Duel.BreakEffect()
			if op==1 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
				local fc=Duel.SelectMatchingCard(tp,s.fusfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mg):GetFirst()
				if fc then
					local mat=Duel.SelectFusionMaterial(tp,fc,mg,nil,tp)
					fc:SetMaterial(mat)
					Duel.SendtoGrave(mat,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
					Duel.BreakEffect()
					Duel.SpecialSummon(fc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
					fc:CompleteProcedure()
				end
			elseif op==2 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
				local sc=Duel.SelectMatchingCard(tp,s.synfilter,tp,LOCATION_EXTRA,0,1,1,nil,tp):GetFirst()
				if sc then
					Duel.SynchroSummon(tp,sc,nil)
				end
			elseif op==3 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
				local xc=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil,tp):GetFirst()
				if xc then
					Duel.XyzSummon(tp,xc,nil)
				end
			end
		end
	end
end