--Endalion the Terminator Dragon
local s,id=GetID()
local CARD_FALLEN_OF_ALBAZ=68468459
local POLY_FUSION_SET=0x46

function s.initial_effect(c)
	--Fusion Summon: 1 "Fallen of Albaz" + 1+ Fusion monsters
	c:EnableReviveLimit()
	if Fusion and Fusion.AddProcMixRep then
		Fusion.AddProcMixRep(c,true,true,s.ffilter,1,99,CARD_FALLEN_OF_ALBAZ)
	elseif aux.AddFusionProcMixRep then
		aux.AddFusionProcMixRep(c,true,true,s.ffilter,1,99,CARD_FALLEN_OF_ALBAZ)
	end
	--Effect 1a: Negate inherent Special Summon and destroy
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_DISABLE_SUMMON|CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_SPSUMMON)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.discon)
	e1:SetCost(s.discost)
	e1:SetTarget(s.distg)
	e1:SetOperation(s.disop)
	c:RegisterEffect(e1)
	--Effect 1b: Negate monster effect that Special Summons and destroy summoned monster(s)
	local e1b=Effect.CreateEffect(c)
	e1b:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1b:SetCategory(CATEGORY_NEGATE|CATEGORY_DESTROY)
	e1b:SetType(EFFECT_TYPE_QUICK_O)
	e1b:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL)
	e1b:SetCode(EVENT_CHAINING)
	e1b:SetRange(LOCATION_MZONE)
	e1b:SetCountLimit(1,id)
	e1b:SetCondition(s.negcon)
	e1b:SetCost(s.discost)
	e1b:SetTarget(s.negtg)
	e1b:SetOperation(s.negop)
	c:RegisterEffect(e1b)
	--Register being sent to the GY this turn
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetOperation(s.regop)
	c:RegisterEffect(e2)
	--End Phase: Set 1 "Polymerization" or "Fusion" Quick-Play Spell from Deck
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE|PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,{id,1})
	e3:SetCondition(s.setcon)
	e3:SetTarget(s.settg)
	e3:SetOperation(s.setop)
	c:RegisterEffect(e3)
end
s.listed_names={CARD_FALLEN_OF_ALBAZ}
s.listed_series={POLY_FUSION_SET}
s.material={CARD_FALLEN_OF_ALBAZ}

function s.ffilter(c,fc,sumtype,tp)
	return c:IsType(TYPE_FUSION)
end

--Effect 1a: Inherent Special Summon negate
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp and Duel.GetCurrentChain(true)==0
end

--Effect 1b: Monster effect that Special Summons
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp or not re:IsActiveType(TYPE_MONSTER)
		or e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) or not Duel.IsChainNegatable(ev) then
		return false
	end
	if re:IsHasCategory(CATEGORY_SPECIAL_SUMMON) or re:IsHasCategory(CATEGORY_FUSION_SUMMON) then
		return true
	end
	local ex,tg,tc=Duel.GetOperationInfo(ev,CATEGORY_SPECIAL_SUMMON)
	return ex and ((tg and #tg>0) or (tc and tc>0))
end

function s.lists_albaz_mat(c)
	if Card.ListsCodeAsMaterial then
		return c:ListsCodeAsMaterial(CARD_FALLEN_OF_ALBAZ)
	elseif aux.IsMaterialListCode then
		return aux.IsMaterialListCode(c,CARD_FALLEN_OF_ALBAZ)
	end
	return false
end
function s.cfilter(c)
	return c:IsType(TYPE_FUSION) and s.lists_albaz_mat(c) and c:IsAbleToGraveAsCost()
end
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_EXTRA,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,#eg,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,#eg,0,0)
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateSummon(eg)
	Duel.Destroy(eg,REASON_EFFECT)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,0,1-tp,1)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local g=Group.CreateGroup()
	g:KeepAlive()
	local reg=Effect.CreateEffect(e:GetHandler())
	reg:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	reg:SetCode(EVENT_SPSUMMON_SUCCESS)
	reg:SetLabelObject(g)
	reg:SetOperation(function(_,_,sg)
		if sg then g:Merge(sg) end
	end)
	reg:SetReset(RESET_CHAIN)
	Duel.RegisterEffect(reg,tp)
	if Duel.NegateActivation(ev) then
		Duel.BreakEffect()
		local dg=g:Filter(Card.IsLocation,nil,LOCATION_MZONE)
		if #dg>0 then
			Duel.Destroy(dg,REASON_EFFECT)
		end
	end
	g:DeleteGroup()
end

--Effect 2: End Phase Set 1 "Polymerization"/"Fusion" Quick-Play Spell from Deck
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
end
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(id)>0
end
function s.setfilter(c)
	return (c:IsSetCard(POLY_FUSION_SET) or c:IsSetCard(0x46))
		and c:IsType(TYPE_SPELL) and c:IsType(TYPE_QUICKPLAY) and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if tc and Duel.SSet(tp,tc)>0 then
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE|EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_CANNOT_TRIGGER)
		e1:SetCondition(s.actlimitcon)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
function s.fusconfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_FUSION)
end
function s.actlimitcon(e)
	return not Duel.IsExistingMatchingCard(s.fusconfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end