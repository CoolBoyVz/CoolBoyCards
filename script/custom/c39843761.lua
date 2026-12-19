--Destruction Sword Tactics
local s,id=GetID()
local BUSTER_BLADER_SET=SET_BUSTER_BLADER or 0xd7
local DESTRUCTION_SWORD_SET=SET_DESTRUCTION_SWORD or 0xd6

function s.initial_effect(c)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--Once per turn, when a "Buster Blader" or "Destruction Sword" monster destroys a monster by battle: Draw 1 card
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_DESTROYING)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(s.drcon)
	e1:SetTarget(s.drtg)
	e1:SetOperation(s.drop)
	c:RegisterEffect(e1)
	--While in GY: Discard 1 "Destruction Sword" card; place this card face-up in your Spell & Trap Zone
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.tfcost)
	e2:SetTarget(s.tftg)
	e2:SetOperation(s.tfop)
	c:RegisterEffect(e2)
	--Bullet 1: Target 1 monster from either GY and equip it to a "Buster Blader" monster you control
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e3:SetCategory(CATEGORY_EQUIP)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,{id,1},EFFECT_COUNT_CODE_OATH)
	e3:SetTarget(s.eqtg)
	e3:SetOperation(s.eqop)
	c:RegisterEffect(e3)
	--Bullet 2: Client-hint marker for "Destruction Sword" discard substitution
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,3)) --str4 in .cdb
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	e4:SetCode(id)
	e4:SetRange(LOCATION_SZONE)
	e4:SetTargetRange(LOCATION_ONFIELD,0)
	e4:SetTarget(s.subtg)
	c:RegisterEffect(e4)
end
s.listed_series={BUSTER_BLADER_SET,DESTRUCTION_SWORD_SET}

function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	local bc=tc:GetBattleTarget()
	return tc:IsControler(tp) and tc:IsFaceup()
		and (tc:IsSetCard(BUSTER_BLADER_SET) or tc:IsSetCard(DESTRUCTION_SWORD_SET))
		and bc and bc:IsReason(REASON_BATTLE)
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(1)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Draw(p,d,REASON_EFFECT)
end

function s.tfcfilter(c)
	return c:IsSetCard(DESTRUCTION_SWORD_SET) and c:IsDiscardable()
end
function s.tfcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tfcfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.DiscardHand(tp,s.tfcfilter,1,1,REASON_COST|REASON_DISCARD)
end
function s.tftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
end
function s.tfop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
	end
end

function s.bbfilter(c)
	return c:IsFaceup() and c:IsSetCard(BUSTER_BLADER_SET) and c:IsType(TYPE_MONSTER)
end
function s.eqfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeEffectTarget(e) and not c:IsForbidden()
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and s.eqfilter(chkc,e,tp) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and Duel.IsExistingMatchingCard(s.bbfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
	local g=Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local bg=Duel.SelectMatchingCard(tp,s.bbfilter,tp,LOCATION_MZONE,0,1,1,nil)
	local bc=bg:GetFirst()
	if not bc or not Duel.Equip(tp,tc,bc,true) then return end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT|RESETS_STANDARD)
	e1:SetValue(function(_,c) return c==bc end)
	tc:RegisterEffect(e1)
	local atk=math.floor(math.max(0,tc:GetTextAttack())/2)
	local def=math.floor(math.max(0,tc:GetTextDefense())/2)
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(atk)
	e2:SetReset(RESET_EVENT|RESETS_STANDARD)
	tc:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	e3:SetValue(def)
	tc:RegisterEffect(e3)
	local code=tc:GetOriginalCodeRule()
	local e4=Effect.CreateEffect(e:GetHandler())
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_DISABLE)
	e4:SetTargetRange(0,LOCATION_MZONE)
	e4:SetLabel(code)
	e4:SetTarget(s.distg)
	e4:SetReset(RESET_EVENT|RESETS_STANDARD)
	tc:RegisterEffect(e4)
	local e5=Effect.CreateEffect(e:GetHandler())
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetCode(EFFECT_DISABLE_EFFECT)
	e5:SetTargetRange(0,LOCATION_MZONE)
	e5:SetLabel(code)
	e5:SetTarget(s.distg)
	e5:SetReset(RESET_EVENT|RESETS_STANDARD)
	tc:RegisterEffect(e5)
	local e6=Effect.CreateEffect(e:GetHandler())
	e6:SetType(EFFECT_TYPE_FIELD)
	e6:SetCode(EFFECT_CANNOT_TRIGGER)
	e6:SetTargetRange(0,LOCATION_ONFIELD|LOCATION_GRAVE|LOCATION_REMOVED|LOCATION_HAND)
	e6:SetLabel(code)
	e6:SetTarget(s.distg)
	e6:SetReset(RESET_EVENT|RESETS_STANDARD)
	tc:RegisterEffect(e6)
end
function s.distg(e,c)
	return c:IsCode(e:GetLabel())
end
function s.subtg(e,c)
	return c:IsSetCard(DESTRUCTION_SWORD_SET)
end

--Equip Cards on field (including monsters equipped to another monster, like Whelp)
function s.eqsubfilter(c)
	return c:IsFaceup() and c:IsLocation(LOCATION_SZONE)
		and (c:IsType(TYPE_EQUIP) or c:GetEquipTarget()~=nil)
		and c:IsAbleToGraveAsCost()
end

--Helper called by "Destruction Sword" discard costs (e.g., Destruction Sword Memories)
function s.CanDiscardSub(tp,fallback_filter)
	local tactic=Duel.GetFirstMatchingCard(function(c)
		return c:IsFaceup() and c:IsCode(id) and c:GetFlagEffect(id)==0
	end,tp,LOCATION_SZONE,0,nil)
	local has_eq=tactic and Duel.IsExistingMatchingCard(s.eqsubfilter,tp,LOCATION_SZONE,0,1,nil)
	local has_disc=Duel.IsExistingMatchingCard(fallback_filter,tp,LOCATION_HAND,0,1,nil)
	return has_eq or has_disc
end
function s.CheckDiscardSub(tp,fallback_filter)
	local tactic=Duel.GetFirstMatchingCard(function(c)
		return c:IsFaceup() and c:IsCode(id) and c:GetFlagEffect(id)==0
	end,tp,LOCATION_SZONE,0,nil)
	local has_eq=tactic and Duel.IsExistingMatchingCard(s.eqsubfilter,tp,LOCATION_SZONE,0,1,nil)
	local has_disc=Duel.IsExistingMatchingCard(fallback_filter,tp,LOCATION_HAND,0,1,nil)
	if not (has_eq or has_disc) then return false end
	if has_eq and (not has_disc or Duel.SelectYesNo(tp,aux.Stringid(id,3))) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local g=Duel.SelectMatchingCard(tp,s.eqsubfilter,tp,LOCATION_SZONE,0,1,1,nil)
		if #g>0 then
			tactic:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
			Duel.SendtoGrave(g,REASON_COST)
			return true
		end
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
	local g=Duel.SelectMatchingCard(tp,fallback_filter,tp,LOCATION_HAND,0,1,1,nil)
	if #g>0 then
		Duel.SendtoGrave(g,REASON_COST|REASON_DISCARD)
		return true
	end
	return false
end