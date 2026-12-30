--Sacred Cabala-Airknight Parshath
local s,id=GetID()
local PARSHATH_SET=SET_PARSHATH or 0x10a
local CARD_SANCTUARY_IN_THE_SKY=56433456

function s.initial_effect(c)
	c:EnableReviveLimit()
	--You can only Special Summon "Sacred Cabala-Airknight Parshath" once per turn
	c:SetSPSummonOnce(id)
	--Fusion Material: 1 "Parshath" monster + 1 monster that was Special Summoned from the Extra Deck
	if Fusion and Fusion.AddProcMix then
		Fusion.AddProcMix(c,true,true,s.matfilter1,s.matfilter2)
	else
		aux.AddFusionProcMix(c,true,true,s.matfilter1,s.matfilter2)
	end
	--Must be Fusion Summoned, or Special Summoned by sending the above listed materials from either field to the GY while you control "The Sanctuary in the Sky"
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(s.splimit)
	c:RegisterEffect(e0)
	local e0b=Effect.CreateEffect(c)
	e0b:SetType(EFFECT_TYPE_FIELD)
	e0b:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e0b:SetCode(EFFECT_SPSUMMON_PROC)
	e0b:SetRange(LOCATION_EXTRA)
	e0b:SetCondition(s.spcon)
	e0b:SetTarget(s.sptg)
	e0b:SetOperation(s.spop)
	c:RegisterEffect(e0b)
	--Effect 1: Unaffected by opponent's card effects while in the Extra Monster Zone
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.immcon)
	e1:SetValue(s.immval)
	c:RegisterEffect(e1)
	--Effect 2: Can attack all monsters your opponent controls, once each
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_ATTACK_ALL)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	--Effect 3: Piercing battle damage
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_PIERCE)
	c:RegisterEffect(e3)
	--Effect 4: If this card inflicts battle damage to your opponent: Draw 1 card (up to twice per turn)
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e4:SetCategory(CATEGORY_DRAW)
	e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_BATTLE_DAMAGE)
	e4:SetCountLimit(2)
	e4:SetCondition(s.drcon)
	e4:SetTarget(s.drtg)
	e4:SetOperation(s.drop)
	c:RegisterEffect(e4)
end
s.listed_series={PARSHATH_SET}
s.listed_names={CARD_SANCTUARY_IN_THE_SKY}

--Fusion Material filters
function s.matfilter1(c,fc,sumtype,tp)
	return c:IsSetCard(PARSHATH_SET,fc,sumtype,tp)
end
function s.matfilter2(c,fc,sumtype,tp)
	return c:IsSummonLocation(LOCATION_EXTRA)
end

--Must be Fusion Summoned (or via its own Contact Fusion procedure)
function s.splimit(e,se,sp,st)
	return (st&SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION
end

--Contact Fusion procedure: send 1 "Parshath" + 1 monster Special Summoned from Extra Deck from either field to GY while you control "The Sanctuary in the Sky"
function s.cfilter1(c)
	return c:IsFaceup() and c:IsSetCard(PARSHATH_SET) and c:IsAbleToGraveAsCost()
end
function s.cfilter2(c)
	return c:IsFaceup() and c:IsSummonLocation(LOCATION_EXTRA) and c:IsAbleToGraveAsCost()
end
function s.cfilter(c)
	return s.cfilter1(c) or s.cfilter2(c)
end
function s.rescon(sg,e,tp,mg)
	if #sg~=2 then return false end
	local c1=sg:GetFirst()
	local c2=sg:GetNext()
	local valid_pair=(s.cfilter1(c1) and s.cfilter2(c2)) or (s.cfilter2(c1) and s.cfilter1(c2))
	return valid_pair and Duel.GetLocationCountFromEx(tp,tp,sg,e:GetHandler())>0
end
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	if not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_SANCTUARY_IN_THE_SKY),tp,LOCATION_ONFIELD,0,1,nil) then
		return false
	end
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	return aux.SelectUnselectGroup(g,e,tp,2,2,s.rescon,0)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.rescon,1,tp,HINTMSG_TOGRAVE,nil,nil,true)
	if #sg==2 then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	end
	return false
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	if not g then return end
	c:SetMaterial(g)
	Duel.SendtoGrave(g,REASON_COST|REASON_MATERIAL)
	g:DeleteGroup()
end

--Effect 1: Unaffected by opponent's card effects while in the Extra Monster Zone
function s.immcon(e)
	return e:GetHandler():GetSequence()>4
end
function s.immval(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer()
end

--Effect 4: Battle damage -> draw 1 card (mandatory, up to twice per turn)
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(1)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Draw(p,d,REASON_EFFECT)
end