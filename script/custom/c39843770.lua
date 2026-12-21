--Aromage Rose
local s,id=GetID()
local AROMA_SET=SET_AROMA or 0xc9
local CARD_AROMA_GARDEN=61587183
local CARD_HUMID_WINDS=92266279
local CARD_DRIED_WINDS=15177750
local CARD_BLESSED_WINDS=52248570
local CARD_SCENTED_WINDS=39843775

function s.initial_effect(c)
	--Effect 1: If Normal Summoned: Activate 1 "Aroma Garden" or "Winds" Continuous Spell/Trap directly from Deck
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(s.acttg)
	e1:SetOperation(s.actop)
	c:RegisterEffect(e1)
	--Effect 2: Once per turn, if you gain LP: Send 1 "Aroma" card from your Deck to the GY
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_RECOVER)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.tgcon)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
	--Effect 3: When a monster(s) is Summoned while your LP < opponent's: Gain LP equal to 1 of those monsters' ATK (face-up on field or in GY)
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e3:SetCategory(CATEGORY_RECOVER)
	e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
	e3:SetCondition(s.reccon)
	e3:SetTarget(s.rectg)
	e3:SetOperation(s.recop)
	c:RegisterEffect(e3)
	local e3b=e3:Clone()
	e3b:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e3b)
	local e3c=e3:Clone()
	e3c:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3c)
end
s.listed_series={AROMA_SET}
s.listed_names={CARD_AROMA_GARDEN,CARD_HUMID_WINDS,CARD_DRIED_WINDS,CARD_BLESSED_WINDS,CARD_SCENTED_WINDS}

--Effect 1: Activate "Aroma Garden" (Field Spell) or "Winds" Continuous Spell/Trap from Deck
function s.actfilter(c,tp)
	if not c or c:IsForbidden() then return false end
	local code=c:GetCode()
	local ocode=c:GetOriginalCode()
	if code==CARD_AROMA_GARDEN or ocode==CARD_AROMA_GARDEN then
		return true
	end
	local is_wind=(code==CARD_SCENTED_WINDS or ocode==CARD_SCENTED_WINDS)
		or (code==CARD_HUMID_WINDS or ocode==CARD_HUMID_WINDS)
		or (code==CARD_DRIED_WINDS or ocode==CARD_DRIED_WINDS)
		or (code==CARD_BLESSED_WINDS or ocode==CARD_BLESSED_WINDS)
	if is_wind then
		return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
	end
	return false
end
function s.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.actfilter,tp,LOCATION_DECK,0,1,nil,tp) end
	--Temporary debug readout (remove once confirmed working)
	Debug.Message("[Aromage Rose] v4 running | SZONE free="..Duel.GetLocationCount(tp,LOCATION_SZONE))
	local found=false
	local dg=Duel.GetFieldGroup(tp,LOCATION_DECK,0)
	for dc in aux.Next(dg) do
		local oc,cc=dc:GetOriginalCode(),dc:GetCode()
		if oc==CARD_SCENTED_WINDS or cc==CARD_SCENTED_WINDS
			or oc==CARD_AROMA_GARDEN or cc==CARD_AROMA_GARDEN then
			found=true
			Debug.Message("  orig="..oc.." code="..cc.." type="..dc:GetType().." forb="..tostring(dc:IsForbidden()).." pass="..tostring(s.actfilter(dc,tp)))
		end
	end
	if not found then
		Debug.Message("  39843775 and 61587183 NOT found in Deck ("..#dg.." cards)")
	end
end
function s.actop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local tc=Duel.SelectMatchingCard(tp,s.actfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
	if not tc then return end
	if tc:IsType(TYPE_FIELD) then
		local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
		if fc then
			Duel.SendtoGrave(fc,REASON_RULE)
			Duel.BreakEffect()
		end
		Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
		local te=tc:GetActivateEffect()
		if te then
			te:UseCountLimit(tp,1,true)
			local tep=tc:GetControler()
			local cost=te:GetCost()
			if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
			Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
		end
	else
		Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
	end
end

--Effect 2: Once per turn, if you gain LP -> send 1 "Aroma" card from Deck to GY
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and ev>0
end
function s.tgfilter(c)
	return c:IsSetCard(AROMA_SET) and c:IsAbleToGrave()
end
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end

--Effect 3: When a monster(s) is Summoned while LP < opponent's -> gain LP equal to 1 of their ATK
function s.reccon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetLP(tp)<Duel.GetLP(1-tp) and eg:IsExists(Card.IsFaceup,1,nil)
end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local g=eg:Filter(Card.IsFaceup,nil)
	Duel.SetTargetCard(g)
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,0)
end
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not (c:IsLocation(LOCATION_MZONE) and c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) then
		return
	end
	local g=eg:Filter(Card.IsFaceup,nil):Filter(Card.IsRelateToEffect,nil,e)
	if #g==0 then return end
	local tc=g:GetFirst()
	if #g>1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
		tc=g:Select(tp,1,1,nil):GetFirst()
	end
	if tc then
		local atk=math.max(0,tc:GetAttack())
		if atk>0 then
			Duel.Recover(tp,atk,REASON_EFFECT)
		end
	end
end